import SwiftUI
import PhotosUI
import SwiftData

struct CarImageView: View {
    @Environment(\.modelContext) private var context
    let car: Car

    @State private var pickerItem: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                carPhoto
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                Image(systemName: "camera.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.appBackground)
                    .padding(8)
                    .background(Color.white)
                    .clipShape(Circle())
                    .padding(10)
            }
        }
        .onChange(of: pickerItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    car.imageData = data
                    try? context.save()
                }
            }
        }
    }

    @ViewBuilder
    private var carPhoto: some View {
        if let data = car.imageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Color.appSurface
                VStack(spacing: 10) {
                    Image(systemName: "car.side.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.white.opacity(0.15))
                    Text("Toque para adicionar uma foto")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.3))
                }
            }
        }
    }
}
