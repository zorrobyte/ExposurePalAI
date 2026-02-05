// MissionMapView.swift
// ExposurePal

import SwiftUI
import MapKit

struct MissionMapView: View {
    let targetCoordinate: CLLocationCoordinate2D
    let targetName: String

    @Environment(LocationManager.self) private var locationManager

    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var route: MKRoute?

    var body: some View {
        Map(position: $cameraPosition) {
            // User location
            UserAnnotation()

            // Target annotation
            Annotation(targetName, coordinate: targetCoordinate) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title)
                    .foregroundStyle(.red)
            }

            // Route if available
            if let route = route {
                MapPolyline(route)
                    .stroke(.blue, lineWidth: 4)
            }
        }
        .mapControls {
            MapCompass()
            MapUserLocationButton()
        }
        .onAppear {
            calculateRoute()
        }
    }

    private func calculateRoute() {
        guard let userLocation = locationManager.location else { return }

        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: userLocation.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: targetCoordinate))
        request.transportType = .walking

        Task {
            let directions = MKDirections(request: request)
            do {
                let response = try await directions.calculate()
                await MainActor.run {
                    route = response.routes.first

                    // Update camera to show both points
                    if let route = route {
                        cameraPosition = .rect(route.polyline.boundingMapRect.insetBy(dx: -500, dy: -500))
                    }
                }
            } catch {
                print("Route calculation failed: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Mini Map for Preview

struct MiniMapView: View {
    let coordinate: CLLocationCoordinate2D

    var body: some View {
        Map {
            Annotation("", coordinate: coordinate) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.red)
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .allowsHitTesting(false)
    }
}

#Preview {
    MissionMapView(
        targetCoordinate: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        targetName: "Coffee Shop"
    )
    .environment(LocationManager.shared)
}
