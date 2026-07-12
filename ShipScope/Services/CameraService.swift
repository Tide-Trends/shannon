import AVFoundation
import SwiftUI
import UIKit

/// Manages the rear camera capture session for the spotter viewfinder.
@Observable
@MainActor
final class CameraService: NSObject {
    private(set) var isRunning = false
    private(set) var permissionGranted = false
    private(set) var lastError: Error?

    let session = AVCaptureSession()

    override init() {
        super.init()
        checkPermission()
    }

    func checkPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permissionGranted = true
        case .notDetermined:
            permissionGranted = false
        default:
            permissionGranted = false
        }
    }

    func requestPermission() async {
        let granted = await AVCaptureDevice.requestAccess(for: .video)
        permissionGranted = granted
        if granted {
            configureSession()
        }
    }

    func configureSession() {
        session.beginConfiguration()
        session.sessionPreset = .high

        session.inputs.forEach { session.removeInput($0) }

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            session.commitConfiguration()
            lastError = CameraError.noDevice
            return
        }

        session.addInput(input)
        session.commitConfiguration()
    }

    func start() {
        guard permissionGranted else { return }
        if session.inputs.isEmpty {
            configureSession()
        }
        guard !session.isRunning else { return }

        Task.detached(priority: .userInitiated) { [session] in
            session.startRunning()
            await MainActor.run { [weak self] in
                self?.isRunning = session.isRunning
            }
        }
    }

    func stop() {
        guard session.isRunning else { return }
        Task.detached(priority: .userInitiated) { [session] in
            session.stopRunning()
            await MainActor.run { [weak self] in
                self?.isRunning = false
            }
        }
    }
}

enum CameraError: LocalizedError {
    case noDevice

    var errorDescription: String? {
        switch self {
        case .noDevice:
            return "No rear camera available on this device."
        }
    }
}

/// UIKit bridge for `AVCaptureVideoPreviewLayer`.
struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {
        uiView.previewLayer.session = session
    }
}

final class PreviewUIView: UIView {
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }
}
