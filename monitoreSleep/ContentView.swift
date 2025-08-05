//
//  ContentView.swift
//  monitoreSleep
//
//  Created by emami-24 on 06.03.25.
//

import SwiftUI
import Foundation

struct ContentView: View {
    @StateObject var viewModel = WebSocketManager()
    var body: some View {
        VStack {
            Text(self.viewModel.message)
                .font(.title)
            
            Button(action: {
                viewModel.isOpened = false
            }, label: {
                Text("Refresh")
            })
            
                .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            self.viewModel.connect()
        }
    }


}

#Preview {
    ContentView()
}

