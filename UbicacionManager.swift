//
//  UbicacionManager.swift
//  caritaap2.0
//
//  Created by Rafael Veana Hernández on 12/11/26.
//

import Foundation
import CoreLocation
import Combine

class UbicacionManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    private let locationManager = CLLocationManager()

    @Published var ubicacionActual: CLLocation?
    @Published var permisoConcedido = false
    @Published var errorUbicacion: String?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func solicitarPermiso() {
        locationManager.requestWhenInUseAuthorization()
    }

    func obtenerUbicacion() {
        locationManager.requestLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {

        case .authorizedWhenInUse, .authorizedAlways:
            permisoConcedido = true
            errorUbicacion = nil

        case .denied, .restricted:
            permisoConcedido = false
            errorUbicacion = "Necesitamos permiso de ubicación para encontrar parroquias cercanas."

        case .notDetermined:
            permisoConcedido = false

        @unknown default:
            permisoConcedido = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let ubicacion = locations.last else { return }

        DispatchQueue.main.async {
            self.ubicacionActual = ubicacion
            self.errorUbicacion = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.errorUbicacion = "No pudimos obtener tu ubicación. Intenta nuevamente."
        }
    }
}

