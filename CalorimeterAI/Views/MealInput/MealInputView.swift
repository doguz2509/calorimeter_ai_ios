//
//  MealInputView.swift
//  CalorimeterAI
//
//  Main meal input screen with text/voice/photo options
//

import SwiftUI

struct MealInputView: View {
    @StateObject private var viewModel = MealInputViewModel()
    @State private var selectedInputMode: InputMode = .text
    
    enum InputMode {
        case text, voice, photo
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Input Mode Selector
                Picker("Input Mode", selection: $selectedInputMode) {
                    Label("Text", systemImage: "text.bubble.fill")
                        .tag(InputMode.text)
                    Label("Voice", systemImage: "mic.fill")
                        .tag(InputMode.voice)
                    Label("Photo", systemImage: "camera.fill")
                        .tag(InputMode.photo)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Content based on selected mode
                switch selectedInputMode {
                case .text:
                    TextInputView(viewModel: viewModel)
                case .voice:
                    VoiceInputView(viewModel: viewModel)
                case .photo:
                    PhotoInputView(viewModel: viewModel)
                }
                
                Spacer()
            }
            .navigationTitle("Add Meal")
            .sheet(isPresented: $viewModel.showingConfirmation) {
                if let parseResponse = viewModel.parseResponse {
                    MealConfirmationView(
                        parseResponse: parseResponse,
                        viewModel: viewModel
                    )
                }
            }
            .alert("Error", isPresented: $viewModel.showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
}

// MARK: - Text Input View
struct TextInputView: View {
    @ObservedObject var viewModel: MealInputViewModel
    @State private var mealText = ""
    
    var body: some View {
        VStack(spacing: 20) {
            // Input Area
            VStack(alignment: .leading, spacing: 10) {
                Text("What did you eat?")
                    .font(.headline)
                
                TextEditor(text: $mealText)
                    .frame(height: 150)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                
                Text("Example: 2 eggs, toast with butter, coffee")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
            
            // Parse Button
            Button(action: {
                Task {
                    await viewModel.parseText(mealText)
                }
            }) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "wand.and.stars")
                    }
                    Text(viewModel.isLoading ? "Parsing..." : "Parse Meal")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(mealText.isEmpty || viewModel.isLoading ? Color.gray : Color.blue)
                .cornerRadius(10)
            }
            .padding(.horizontal)
            .disabled(mealText.isEmpty || viewModel.isLoading)
            
            Spacer()
        }
    }
}

// MARK: - Voice Input View
struct VoiceInputView: View {
    @ObservedObject var viewModel: MealInputViewModel
    @State private var isRecording = false
    @State private var recordingDuration: TimeInterval = 0
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Recording Animation
            ZStack {
                Circle()
                    .fill(isRecording ? Color.red.opacity(0.2) : Color.blue.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .scaleEffect(isRecording ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isRecording)
                
                Image(systemName: isRecording ? "mic.fill" : "mic")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(isRecording ? .red : .blue)
            }
            
            // Recording Duration
            if isRecording {
                Text(String(format: "%02d:%02d", Int(recordingDuration) / 60, Int(recordingDuration) % 60))
                    .font(.system(size: 32, weight: .semibold, design: .monospaced))
                    .foregroundColor(.red)
            } else {
                Text("Tap to record your meal")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            
            // Record Button
            Button(action: toggleRecording) {
                Text(isRecording ? "Stop Recording" : "Start Recording")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(isRecording ? Color.red : Color.blue)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            .disabled(viewModel.isLoading)
            
            if viewModel.isLoading {
                HStack {
                    ProgressView()
                    Text("Processing audio...")
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        isRecording = true
        recordingDuration = 0
        
        // Start timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            recordingDuration += 0.1
            if recordingDuration >= Config.maxRecordingDuration {
                stopRecording()
            }
        }
        
        // TODO: Implement actual audio recording
        viewModel.startRecording()
    }
    
    private func stopRecording() {
        isRecording = false
        timer?.invalidate()
        timer = nil
        
        // TODO: Implement actual audio recording stop and upload
        Task {
            await viewModel.stopRecordingAndProcess()
        }
    }
}

// MARK: - Photo Input View
struct PhotoInputView: View {
    @ObservedObject var viewModel: MealInputViewModel
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    
    var body: some View {
        VStack(spacing: 20) {
            // Image Preview
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(10)
                    .padding()
            } else {
                VStack(spacing: 15) {
                    Image(systemName: "camera.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)
                    
                    Text("Take a photo or select from library")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding()
            }
            
            // Action Buttons
            HStack(spacing: 15) {
                Button(action: { showingImagePicker = true }) {
                    Label("Choose Photo", systemImage: "photo.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                
                if selectedImage != nil {
                    Button(action: processImage) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "wand.and.stars")
                            }
                            Text("Analyze")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(10)
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(image: $selectedImage)
        }
    }
    
    private func processImage() {
        guard let image = selectedImage else { return }
        Task {
            await viewModel.processPhoto(image)
        }
    }
}

#Preview {
    MealInputView()
}
