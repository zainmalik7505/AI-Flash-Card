//
//  OCRView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import SwiftUI
import PhotosUI

struct OCRView: View {
    @State private var viewModel: OCRViewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    private let container: AppContainer

    init(router: AppRouter, container: AppContainer) {
        self.container = container
        _viewModel = State(initialValue: OCRViewModel(
            extractTextUseCase: container.extractTextUseCase
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DSSpacing.xl) {
                    headerSection
                    imageSourceSection
                    selectedImagesSection
                    resultSection
                    actionSection
                }
                .padding(.horizontal, DSSpacing.lg)
                .padding(.top, DSSpacing.md)
            }
            .navigationTitle("Scan Notes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $viewModel.showCamera) {
                CameraView { image in
                    viewModel.showCamera = false
                    Task { await viewModel.processCamera(image: image) }
                }
            }
        }
        .onChange(of: viewModel.selectedItems) {
            Task { await viewModel.loadSelectedImages() }
        }
    }

    private var headerSection: some View {
        VStack(spacing: DSSpacing.xs) {
            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 44))
                .foregroundStyle(DSColors.primary)
            Text("Scan your notes or textbook pages to extract text for flashcard generation.")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var imageSourceSection: some View {
        HStack(spacing: DSSpacing.md) {
            Button {
                viewModel.showCamera = true
            } label: {
                Label("Camera", systemImage: "camera.fill")
                    .font(DSTypography.headline)
                    .foregroundStyle(DSColors.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DSSpacing.md)
                    .background(DSColors.primaryLight)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            PhotosPicker(
                selection: $viewModel.selectedItems,
                maxSelectionCount: 5,
                matching: .images
            ) {
                Label("Photos", systemImage: "photo.on.rectangle")
                    .font(DSTypography.headline)
                    .foregroundStyle(DSColors.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DSSpacing.md)
                    .background(DSColors.primaryLight)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    @ViewBuilder
    private var selectedImagesSection: some View {
        if !viewModel.selectedImages.isEmpty {
            VStack(alignment: .leading, spacing: DSSpacing.sm) {
                Text("\(viewModel.selectedImages.count) image(s) selected")
                    .font(DSTypography.caption)
                    .foregroundStyle(DSColors.textSecondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DSSpacing.sm) {
                        ForEach(Array(viewModel.selectedImages.enumerated()), id: \.offset) { _, image in
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var resultSection: some View {
        switch viewModel.state {
        case .idle:
            EmptyView()
        case .processing:
            DSCard {
                VStack(spacing: DSSpacing.md) {
                    ProgressView()
                    Text("Extracting text...")
                        .font(DSTypography.callout)
                        .foregroundStyle(DSColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DSSpacing.lg)
            }
        case .success(let text):
            DSCard {
                VStack(alignment: .leading, spacing: DSSpacing.sm) {
                    HStack {
                        Label("Extracted Text", systemImage: "checkmark.circle.fill")
                            .font(DSTypography.headline)
                            .foregroundStyle(DSColors.success)
                        Spacer()
                        Text("\(text.split(separator: " ").count) words")
                            .font(DSTypography.caption)
                            .foregroundStyle(DSColors.textSecondary)
                    }
                    ScrollView {
                        Text(text)
                            .font(DSTypography.body)
                            .foregroundStyle(DSColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 200)
                }
            }
        case .failure(let error):
            DSCard {
                VStack(spacing: DSSpacing.sm) {
                    Label("Extraction Failed", systemImage: "xmark.circle.fill")
                        .font(DSTypography.headline)
                        .foregroundStyle(DSColors.error)
                    Text(error.errorDescription ?? "Unknown error")
                        .font(DSTypography.body)
                        .foregroundStyle(DSColors.textSecondary)
                        .multilineTextAlignment(.center)
                    Button("Try Again") { viewModel.clearSelection() }
                        .font(DSTypography.callout)
                        .foregroundStyle(DSColors.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DSSpacing.sm)
            }
        }
    }

    @ViewBuilder
    private var actionSection: some View {
        if viewModel.hasExtractedText {
            VStack(spacing: DSSpacing.sm) {
                DSButton(title: "Use This Text", style: .primary) {
                    // Store extracted text and dismiss
                    // Parent RouterView will handle presenting generate sheet
                    // via the ocr route completion
                    dismiss()
                }
                DSButton(title: "Clear & Scan Again", style: .ghost) {
                    viewModel.clearSelection()
                }
            }
        }
    }
}
