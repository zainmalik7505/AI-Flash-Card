//
//  CameraView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import SwiftUI
import UIKit

// WHY wrap UIImagePickerController instead of using the new
// camera APIs?
// SwiftUI doesn't have a native camera view yet (only photo picker).
// UIViewControllerRepresentable bridges UIKit camera into SwiftUI cleanly.

struct CameraView: UIViewControllerRepresentable {

    var onCapture: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (UIImage) -> Void

        init(onCapture: @escaping (UIImage) -> Void) {
            self.onCapture = onCapture
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            // WHY .editedImage with fallback to .originalImage?
            // If the user crops/rotates, editedImage has their changes.
            // If they don't edit, editedImage is nil — fall back to original.
            if let image = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
                onCapture(image)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}
