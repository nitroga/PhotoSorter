import Photos
import UIKit
import Observation

@Observable
final class SorterViewModel {

    // MARK: - State

    var authorizationStatus: PHAuthorizationStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    var assets: [PHAsset] = []
    var currentIndex: Int = 0
    var currentImage: UIImage?
    var isLoadingFromNetwork: Bool = false
    var pendingDeletes: [PHAsset] = []
    var isDeletionInProgress: Bool = false
    var deletionError: Error?

    private let model = PhotoLibraryModel()

    // MARK: - Authorization

    func requestAuthorization() {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
            DispatchQueue.main.async {
                self?.authorizationStatus = status
                if status == .authorized || status == .limited {
                    self?.loadLibrary()
                }
            }
        }
    }

    // MARK: - Library

    func loadLibrary() {
        assets = model.fetchAllPhotos()
        currentIndex = 0
        pendingDeletes = []
        Task { await loadCurrentImage() }
    }

    func loadCurrentImage() async {
        guard currentIndex < assets.count else {
            currentImage = nil
            return
        }
        let asset = assets[currentIndex]
        isLoadingFromNetwork = false

        do {
            let image = try await model.loadImage(
                for: asset,
                targetSize: PHImageManager.cardTargetSize
            ) { [weak self] progress in
                self?.isLoadingFromNetwork = progress < 1.0
            }
            if currentIndex < assets.count && assets[currentIndex] == asset {
                currentImage = image
                isLoadingFromNetwork = false
            }
        } catch {
            isLoadingFromNetwork = false
        }
    }

    // MARK: - Sorting actions

    func keep() {
        advance()
    }

    func delete() {
        if currentIndex < assets.count {
            pendingDeletes.append(assets[currentIndex])
        }
        advance()
    }

    private func advance() {
        currentIndex += 1
        Task { await loadCurrentImage() }
    }

    // MARK: - Deletion

    func flushDeletes() async {
        guard !pendingDeletes.isEmpty else { return }
        isDeletionInProgress = true
        do {
            try await model.deleteAssets(pendingDeletes)
            pendingDeletes = []
        } catch {
            deletionError = error
        }
        isDeletionInProgress = false
    }

    func startOver() {
        loadLibrary()
    }

    // MARK: - Computed

    var isComplete: Bool { currentIndex >= assets.count && !assets.isEmpty }
    var progress: String {
        guard !assets.isEmpty else { return "" }
        return "\(min(currentIndex + 1, assets.count)) of \(assets.count)"
    }
}
