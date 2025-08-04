//
//  ContentView.swift
//  Video cache
//
//  Created by Siddhartha Acharya on 28/08/24.
//

import SwiftUI
import AVKit
import AVFoundation
import Foundation

struct ContentView: View {
    var body: some View {
        VStack {
            Video()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

public enum Result<T> {
    case success(T)
    case failure
}

class CacheManager {

    static let shared = CacheManager()
    private let fileManager = FileManager.default
    private lazy var mainDirectoryUrl: URL = {

    let documentsUrl = self.fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        return documentsUrl
    }()

    func getFileWith(stringUrl: String, completionHandler: @escaping (Result<URL>) -> Void ) {
        let file = directoryFor(stringUrl: stringUrl)

        //return file path if already exists in cache directory
        guard !fileManager.fileExists(atPath: file.path)  else {
            completionHandler(Result.success(file))
            return
        }

        DispatchQueue.global().async {

            if let videoData = NSData(contentsOf: URL(string: stringUrl)!) {
                videoData.write(to: file, atomically: true)

                DispatchQueue.main.async {
                    completionHandler(Result.success(file))
                }
            } else {
                DispatchQueue.main.async {
                    completionHandler(Result.failure)
                }
            }
        }
    }

    private func directoryFor(stringUrl: String) -> URL {
        let fileURL = URL(string: stringUrl)!.lastPathComponent
        let file = self.mainDirectoryUrl.appendingPathComponent(fileURL)

        return file
    }
}

struct Video: View {
    private let rotationChangePublisher = NotificationCenter.default
           .publisher(for: UIDevice.orientationDidChangeNotification)
       @State private var isOrientationLocked = false
    let player1 = AVPlayer(url: URL(string: "")!) /// add your video link
    var body: some View {
       VideoPlayer(player: player1)
    }
}

struct cookPlayerView : UIViewControllerRepresentable {
    var playerId: String
    func makeUIViewController(context: UIViewControllerRepresentableContext<cookPlayerView>) -> AVPlayerViewController {
        let player1 = AVPlayer(url: URL(string: playerId)!)
        let controller = AVPlayerViewController()
        controller.player = player1
        controller.player?.play()
        return controller
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: UIViewControllerRepresentableContext<cookPlayerView>)  {
       
    }
}

