//
//  VozManager.swift
//  caritaap2.0
//
//  Created by Rafael Veana Hernández on 15/11/26.
//



import SwiftUI
import AVFoundation
import UIKit

@MainActor
final class VozManager: NSObject {

    static let shared = VozManager()

    private let sintetizador = AVSpeechSynthesizer()

    private var pantallaActiva: String?
    private var tareaDetener: Task<Void, Never>?

    private override init() {
        super.init()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(actualizarVoiceOver),
            name: UIAccessibility.voiceOverStatusDidChangeNotification,
            object: nil
        )
    }

    @objc private func actualizarVoiceOver() {
        if UIAccessibility.isVoiceOverRunning {
            detener()
        }
    }

    func hablar(_ texto: String, pantalla: String) {

        tareaDetener?.cancel()
        tareaDetener = nil

        guard UserDefaults.standard.bool(forKey: "sonidoOrientativo"),
              !UIAccessibility.isVoiceOverRunning else {
            detener()
            return
        }

        // Registrar qué pantalla es responsable de la voz.
        pantallaActiva = pantalla

        // Sustituir cualquier lectura anterior.
        sintetizador.stopSpeaking(at: .immediate)

        let instruccion = AVSpeechUtterance(string: texto)
        instruccion.voice = AVSpeechSynthesisVoice(language: "es-MX")
        instruccion.rate = AVSpeechUtteranceDefaultSpeechRate

        sintetizador.speak(instruccion)
    }

    // Detener inmediatamente al apagar el interruptor.
    func detener() {

        tareaDetener?.cancel()
        tareaDetener = nil

        pantallaActiva = nil

        sintetizador.stopSpeaking(at: .immediate)
    }

    // Detener únicamente si la voz todavía pertenece a esa pantalla.
    func detenerAlSalir(pantalla: String) {

        tareaDetener?.cancel()

        tareaDetener = Task { [weak self] in

            do {
                try await Task.sleep(nanoseconds: 400_000_000)
            } catch {
                return
            }

            guard let self = self else { return }

            // Si otra pantalla ya comenzó a hablar, no detenerla.
            guard self.pantallaActiva == pantalla else {
                return
            }

            self.sintetizador.stopSpeaking(at: .immediate)
            self.pantallaActiva = nil
            self.tareaDetener = nil
        }
    }
}
