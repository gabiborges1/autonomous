import SwiftUI

struct CarImageView: View {
    let brand: String
    let model: String

    @State private var imageURL: URL? = nil
    @State private var isLoading = true

    var body: some View {
        Group {
            if let url = imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        placeholder
                    case .empty:
                        loadingView
                    @unknown default:
                        placeholder
                    }
                }
            } else if isLoading {
                loadingView
            } else {
                placeholder
            }
        }
        .task(id: "\(brand)-\(model)") {
            isLoading = true
            imageURL = await CarImageService.fetchImageURL(brand: brand, model: model)
            isLoading = false
        }
    }

    private var loadingView: some View {
        ZStack {
            Color.appSurface
            ProgressView()
                .tint(.white.opacity(0.4))
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var placeholder: some View {
        Image(systemName: "car.side.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.white.opacity(0.2))
            .padding(24)
    }
}
