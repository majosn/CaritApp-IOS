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

        // Comprobar si ya existe un permiso de ubicación.
        actualizarEstadoPermiso()
    }

    // Solicitar permiso para utilizar la ubicación.
    func solicitarPermiso() {

        let estado = locationManager.authorizationStatus

        switch estado {

        case .authorizedWhenInUse, .authorizedAlways:
            permisoConcedido = true
            obtenerUbicacion()

        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()

        case .denied, .restricted:
            permisoConcedido = false
            errorUbicacion = "Necesitamos permiso de ubicación. Actívalo desde los ajustes de tu iPhone."

        @unknown default:
            permisoConcedido = false
        }
    }

    // Obtener la ubicación actual.
    func obtenerUbicacion() {

        let estado = locationManager.authorizationStatus

        guard estado == .authorizedWhenInUse || estado == .authorizedAlways else {

            solicitarPermiso()
            return
        }

        permisoConcedido = true
        errorUbicacion = nil

        locationManager.requestLocation()
    }

    // Actualizar el estado del permiso.
    private func actualizarEstadoPermiso() {

        let estado = locationManager.authorizationStatus

        switch estado {

        case .authorizedWhenInUse, .authorizedAlways:
            permisoConcedido = true

        case .denied, .restricted:
            permisoConcedido = false
            errorUbicacion = "Necesitamos permiso de ubicación para encontrar parroquias cercanas."

        case .notDetermined:
            permisoConcedido = false

        @unknown default:
            permisoConcedido = false
        }
    }

    // Detectar cambios en los permisos de ubicación.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {

        actualizarEstadoPermiso()

        switch manager.authorizationStatus {

        case .authorizedWhenInUse, .authorizedAlways:

            // Cuando el usuario acepta el permiso,
            // solicitar automáticamente su ubicación.
            obtenerUbicacion()

        case .denied, .restricted:

            errorUbicacion = "Necesitamos permiso de ubicación para encontrar parroquias cercanas."

        case .notDetermined:
            break

        @unknown default:
            break
        }
    }

    // Recibir la ubicación obtenida.
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {

        guard let ubicacion = locations.last else {
            return
        }

        DispatchQueue.main.async {

            self.ubicacionActual = ubicacion
            self.errorUbicacion = nil
            self.permisoConcedido = true

            print("Ubicación obtenida correctamente:")
            print("Latitud: \(ubicacion.coordinate.latitude)")
            print("Longitud: \(ubicacion.coordinate.longitude)")
        }
    }

    // Manejar errores del GPS.
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {

        DispatchQueue.main.async {

            self.errorUbicacion = "No pudimos obtener tu ubicación. Intenta nuevamente."

            print("Error al obtener ubicación: \(error.localizedDescription)")
        }
    }
}
