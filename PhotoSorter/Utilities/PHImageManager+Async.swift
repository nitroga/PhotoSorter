import Photos
import UIKit

// Thin type-safe wrapper so callers get a consistent target size for the card.
extension PHImageManager {
    static let cardTargetSize = CGSize(width: 1080, height: 1080)
}
