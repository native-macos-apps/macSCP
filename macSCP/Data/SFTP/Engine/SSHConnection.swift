//
//  SSHConnection.swift
//  macSCP
//
//  SSH Connection Manager handling TCP connection, NIOSSH handshake, and Channel Multiplexing
//

import Foundation
import NIOCore
import NIOPosix
@preconcurrency import NIOSSH

nonisolated enum SSHClientAuthentication: Sendable {
    case password(username: String, password: String)
    case privateKey(username: String, key: NIOSSHPrivateKey)

    func makeDelegate() -> any NIOSSHClientUserAuthenticationDelegate {
        switch self {
        case .password(let username, let password):
            return SimplePasswordDelegate(username: username, password: password)
        case .privateKey(let username, let key):
            return SSHKeyUserAuthDelegate(username: username, privateKey: key)
        }
    }
}

/// Records the first error raised on the parent channel so the real cause of a
/// handshake failure (host key mismatch, auth rejected, ...) is not masked by the
/// generic "channel closed" error that follows it.
nonisolated final class ParentChannelErrorRecorder: ChannelInboundHandler, @unchecked Sendable {
    typealias InboundIn = Any

    private let lock = NSLock()
    nonisolated(unsafe) private var firstError: Error?

    var recordedError: Error? {
        lock.lock()
        defer { lock.unlock() }
        return firstError
    }

    nonisolated func errorCaught(context: ChannelHandlerContext, error: Error) {
        record(error)
        context.fireErrorCaught(error)
    }

    /// Records an error out-of-band (e.g. from a handshake delegate) if none was recorded yet.
    nonisolated func record(_ error: Error) {
        lock.lock()
        if firstError == nil { firstError = error }
        lock.unlock()
    }
}

actor SSHConnection {
    private var group: MultiThreadedEventLoopGroup?
    private var channel: Channel?
    private var sshHandler: NIOLoopBound<NIOSSHHandler>?

    init() {}

    func connect(
        host: String,
        port: Int,
        authentication: SSHClientAuthentication
    ) async throws -> SFTPClient {
        let (sshHandler, errorRecorder) = try await connectTransport(
            host: host,
            port: port,
            authentication: authentication
        )

        do {
            return try await establishSFTP(sshHandler: sshHandler)
        } catch {
            // Surface the real handshake error (e.g. host key mismatch) instead of
            // the generic "channel closed" that follows it.
            if let recorded = errorRecorder.recordedError {
                throw recorded
            }
            throw error
        }
    }

    func connectShell(
        host: String,
        port: Int,
        authentication: SSHClientAuthentication,
        cols: Int,
        rows: Int,
        onData: @escaping @Sendable ([UInt8]) -> Void,
        onClose: @escaping @Sendable (Int?, Error?) -> Void
    ) async throws -> SSHShellChannel {
        let (sshHandler, errorRecorder) = try await connectTransport(
            host: host,
            port: port,
            authentication: authentication
        )

        do {
            return try await establishShell(
                sshHandler: sshHandler,
                cols: cols,
                rows: rows,
                onData: onData,
                onClose: onClose
            )
        } catch {
            if let recorded = errorRecorder.recordedError {
                throw recorded
            }
            throw error
        }
    }

    private func connectTransport(
        host: String,
        port: Int,
        authentication: SSHClientAuthentication
    ) async throws -> (NIOLoopBound<NIOSSHHandler>, ParentChannelErrorRecorder) {
        let group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        self.group = group

        let errorRecorder = ParentChannelErrorRecorder()
        let bootstrap = ClientBootstrap(group: group)
            .channelOption(ChannelOptions.socketOption(.so_reuseaddr), value: 1)
            .channelOption(ChannelOptions.connectTimeout, value: .seconds(15))

        let channel = try await bootstrap.connect(host: host, port: port).get()
        let sshHandler = try await channel.eventLoop.submit {
            let clientConfig = SSHClientConfiguration(
                userAuthDelegate: authentication.makeDelegate(),
                serverAuthDelegate: KnownHostsServerAuthDelegate(host: host, port: port, failureRecorder: errorRecorder)
            )
            let handler = NIOSSHHandler(
                role: .client(clientConfig),
                allocator: ByteBufferAllocator(),
                inboundChildChannelInitializer: nil
            )
            try channel.pipeline.syncOperations.addHandler(handler)
            try channel.pipeline.syncOperations.addHandler(errorRecorder)
            return NIOLoopBound(handler, eventLoop: channel.eventLoop)
        }.get()
        self.sshHandler = sshHandler
        self.channel = channel

        return (sshHandler, errorRecorder)
    }

    private func openSessionChannel(
        using sshHandler: NIOLoopBound<NIOSSHHandler>,
        handler: any ChannelHandler & Sendable
    ) async throws -> Channel {
        let eventLoop = sshHandler.eventLoop
        let promise = eventLoop.makePromise(of: Channel.self)
        eventLoop.execute {
            sshHandler.value.createChannel(promise, channelType: .session) { childChannel, _ in
                childChannel.pipeline.addHandler(handler)
            }
        }
        return try await promise.futureResult.get()
    }

    private func establishShell(
        sshHandler: NIOLoopBound<NIOSSHHandler>,
        cols: Int,
        rows: Int,
        onData: @escaping @Sendable ([UInt8]) -> Void,
        onClose: @escaping @Sendable (Int?, Error?) -> Void
    ) async throws -> SSHShellChannel {
        let shellHandler = SSHShellChannelHandler(onData: onData, onClose: onClose)
        let childChannel = try await openSessionChannel(using: sshHandler, handler: shellHandler)

        // 1. Request PTY allocation (xterm-256color)
        let ptyRequest = SSHChannelRequestEvent.PseudoTerminalRequest(
            wantReply: true,
            term: "xterm-256color",
            terminalCharacterWidth: max(1, cols),
            terminalRowHeight: max(1, rows),
            terminalPixelWidth: 0,
            terminalPixelHeight: 0,
            terminalModes: SSHTerminalModes([:])
        )
        try await sendChannelRequest(
            ptyRequest,
            name: "PTY request",
            on: childChannel,
            handler: shellHandler
        )

        // 2. Request interactive login shell
        let shellRequest = SSHChannelRequestEvent.ShellRequest(wantReply: true)
        try await sendChannelRequest(
            shellRequest,
            name: "Shell request",
            on: childChannel,
            handler: shellHandler
        )

        return SSHShellChannel(channel: childChannel)
    }

    private func sendChannelRequest(
        _ event: any Sendable,
        name: String,
        on childChannel: Channel,
        handler: SSHShellChannelHandler
    ) async throws {
        let replyPromise = childChannel.eventLoop.makePromise(of: Void.self)
        childChannel.eventLoop.execute {
            handler.expectRequestReply(replyPromise, name: name)
            let timeoutTask = childChannel.eventLoop.scheduleTask(in: .seconds(15)) {
                replyPromise.fail(AppError.connectionTimeout)
            }
            replyPromise.futureResult.whenComplete { _ in
                timeoutTask.cancel()
            }
            childChannel.triggerUserOutboundEvent(event, promise: nil)
        }
        try await replyPromise.futureResult.get()
    }

    private func establishSFTP(sshHandler: NIOLoopBound<NIOSSHHandler>) async throws -> SFTPClient {
        let sftpHandler = SFTPChannelHandler()
        let childChannel = try await openSessionChannel(using: sshHandler, handler: sftpHandler)

        // Request SFTP subsystem and wait for server ChannelSuccessEvent (RFC 4254)
        let subsystemPromise = childChannel.eventLoop.makePromise(of: Void.self)
        try await childChannel.eventLoop.submit {
            sftpHandler.setSubsystemPromise(subsystemPromise)
        }.get()

        let timeoutTask = childChannel.eventLoop.scheduleTask(in: .seconds(15)) {
            subsystemPromise.fail(AppError.connectionTimeout)
        }
        subsystemPromise.futureResult.whenComplete { _ in
            timeoutTask.cancel()
        }

        let subsystemRequest = SSHChannelRequestEvent.SubsystemRequest(subsystem: "sftp", wantReply: true)
        try await childChannel.triggerUserOutboundEvent(subsystemRequest)

        // Await confirmation that the server has successfully launched the SFTP subsystem
        try await subsystemPromise.futureResult.get()

        let client = SFTPClient(channel: childChannel)
        try await childChannel.eventLoop.submit {
            sftpHandler.delegate = client
        }.get()
        try await client.initialize()

        return client
    }

    func executeCommand(_ command: String) async throws -> String {
        guard let channel = channel, let sshHandler = sshHandler else {
            throw AppError.notConnected
        }

        let execHandler = SSHExecHandler(eventLoop: channel.eventLoop)
        let childChannel = try await openSessionChannel(using: sshHandler, handler: execHandler)
        let request = SSHChannelRequestEvent.ExecRequest(command: command, wantReply: true)
        try await childChannel.triggerUserOutboundEvent(request)

        return try await execHandler.resultPromise.futureResult.get()
    }

    func disconnect() async {
        try? await channel?.close()
        try? await group?.shutdownGracefully()
        channel = nil
        sshHandler = nil
        group = nil
    }
}
