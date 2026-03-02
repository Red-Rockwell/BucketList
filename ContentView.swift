//
//  ContentView.swift
//  BucketList
//
//  Created by John Bradshaw on 02/10/2025.
//



import MapKit
import SwiftUI

struct ContentView: View {
    @State private var viewModel = ViewModel()
    
    @State private var cameraPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 56, longitude: -3),
            span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
        )
    )
    
    
    var body: some View {
        if viewModel.isUnlocked {
            ZStack {
                MapReader { proxy in
                    Map(initialPosition: cameraPosition) {
                        ForEach(viewModel.locations) { location in
                            Annotation(location.name, coordinate: location.coordinate) {
                                Image(systemName: "star.circle")
                                    .resizable()
                                    .foregroundStyle(.red)
                                    .background(.white)
                                    .clipShape(.circle)
                                    .shadow(radius: 3)
                                    .onTapGesture(count: 2) {
                                        viewModel.selectedPlace = location
                                    }
                            }
                        }
                    }
                    .mapStyle(.hybrid)
                    .sheet(item: $viewModel.selectedPlace) { place in
                        Text(place.name)
                        
                        EditView(location: place) { newLocation in
                            viewModel.update(location: newLocation)
                            
                        }
                    }
                    .onTapGesture { position in
                        if let coordinate = proxy.convert(position, from: .local) {
                            viewModel.addLocation(at: coordinate)
                        }
                    }
                }
            }
        } else {
            Button("Unlock Places", action: viewModel.authenticate)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(.capsule)
        }
    }
}

#Preview {
    ContentView()
}
