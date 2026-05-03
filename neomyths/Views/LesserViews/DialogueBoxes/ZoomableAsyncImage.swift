//
//  ZoomableAsyncImage.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/11/25.
//
import SwiftUI

struct ZoomableAsyncImage: View {
    let url: URL

    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero

    var body: some View {
        AsyncImage(url: url) { phase in
            if case .success(let img) = phase {
                img.resizable()
                   .scaledToFit()
                   .scaleEffect(scale)
                   .offset(offset)
                   .gesture(
                       MagnificationGesture()
                           .onChanged { scale = $0 }
                           .simultaneously(with:
                               DragGesture()
                                 .onChanged { offset = $0.translation })
                   )
                   .animation(.easeInOut, value: scale)
            } else if phase.error != nil {
                Image(systemName: "xmark.octagon")
                    .font(.largeTitle)
                    .foregroundColor(.red)
            } else {
                ProgressView()
            }
        }
    }
}
#Preview {
    ZoomableAsyncImage(url: URL(string: "https://images.igdb.com/igdb/image/upload/t_thumb/co45xc.jpg")!)
}
