//
//  HistoryView.swift
//  CalorimeterAI
//
//  Historical meals browser
//

import SwiftUI

struct HistoryView: View {
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationView {
            VStack {
                Text("History View")
                    .font(.title)
                Text("Coming soon: Browse meals by date")
                    .foregroundColor(.gray)
            }
            .navigationTitle("History")
        }
    }
}

#Preview {
    HistoryView()
}
