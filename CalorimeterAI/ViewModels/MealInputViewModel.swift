//
//  MealInputViewModel.swift
//  CalorimeterAI
//
//  View model for meal input logic
//

import Foundation
import UIKit
import AVFoundation

@MainActor
class MealInputViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var showingError = false
    @Published var errorMessage: String?
    @Published var showingConfirmation = false
    @Published var parseResponse: ParseResponse?
    
    private let apiClient = APIClient.shared
    private var audioRecorder: AVAudioRecorder?
    private var audioURL: URL?
    
    // MARK: - Text Parsing
    
    func parseText(_ text: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let response = try await apiClient.parseMeal(text: text)
            parseResponse = response
            showingConfirmation = true
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
    
    // MARK: - Voice Recording
    
    func startRecording() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
            
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            audioURL = documentsPath.appendingPathComponent("recording_\(UUID().uuidString).m4a")
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: audioURL!, settings: settings)
            audioRecorder?.record()
        } catch {
            errorMessage = "Failed to start recording: \(error.localizedDescription)"
            showingError = true
        }
    }
    
    func stopRecordingAndProcess() async {
        audioRecorder?.stop()
        
        guard let url = audioURL else {
            errorMessage = "No recording found"
            showingError = true
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let audioData = try Data(contentsOf: url)
            let response = try await apiClient.uploadAudio(audioData: audioData, language: "en")
            parseResponse = response
            showingConfirmation = true
            
            // Cleanup
            try? FileManager.default.removeItem(at: url)
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
    
    // MARK: - Photo Processing
    
    func processPhoto(_ image: UIImage) async {
        isLoading = true
        defer { isLoading = false }
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "Failed to process image"
            showingError = true
            return
        }
        
        // Check size limit
        if imageData.count > Config.maxImageSize {
            errorMessage = "Image too large. Please choose a smaller image."
            showingError = true
            return
        }
        
        do {
            let response = try await apiClient.uploadPhoto(imageData: imageData)
            parseResponse = response
            showingConfirmation = true
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
    
    // MARK: - Save Meal
    
    func saveMeal(draftId: String) async -> Bool {
        guard let userId = AuthService.shared.currentUserId,
              let response = parseResponse else {
            errorMessage = "Missing user ID or parse response"
            showingError = true
            return false
        }
        
        isLoading = true
        defer { isLoading = false }
        
        // Convert ParseResponse to dictionary for parsed field
        let parsedDict: [String: AnyCodable] = [
            "type": AnyCodable("meal_parse"),
            "input_text": AnyCodable(response.inputText),
            "items": AnyCodable(response.items.map { item in
                [
                    "name": item.name,
                    "category": item.category as Any,
                    "kcal": item.kcal as Any,
                    "protein_g": item.proteinG as Any,
                    "fat_g": item.fatG as Any,
                    "carbs_g": item.carbsG as Any
                ]
            }),
            "total": AnyCodable([
                "kcal": response.total.kcal,
                "protein_g": response.total.proteinG,
                "fat_g": response.total.fatG,
                "carbs_g": response.total.carbsG
            ])
        ]
        
        let request = MealRequest(
            userId: userId,
            chatId: nil,
            source: "ios_app",
            inputText: response.inputText,
            parsed: parsedDict,
            metadata: nil,
            draftId: draftId
        )
        
        do {
            _ = try await apiClient.saveMeal(request: request)
            return true
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
            return false
        }
    }
}

// MARK: - Image Picker (UIKit Bridge)
import PhotosUI

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.presentationMode.wrappedValue.dismiss()
            
            guard let provider = results.first?.itemProvider else { return }
            
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.image = image as? UIImage
                    }
                }
            }
        }
    }
}
