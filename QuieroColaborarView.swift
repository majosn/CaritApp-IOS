//
//  QuieroColaborarView.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//



import SwiftUI
import UIKit

struct QuieroColaborarView: View {

    // Variables de los campos
    @State private var concepto = ""
    @State private var cantidad = ""

    @Environment(\.dismiss) var dismiss
    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true
    @State private var instruccionesLeidas = false

    private let identificadorPantalla = "quieroColaborar"

    // Validar que el concepto no esté vacío
    private var conceptoValido: Bool {
        !concepto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // Validar que la cantidad sea numérica y mayor que cero
    private var cantidadValida: Bool {
        let cantidadNormalizada = cantidad
            .replacingOccurrences(of: ",", with: ".")

        guard let valor = Double(cantidadNormalizada) else {
            return false
        }

        return valor > 0
    }

    // Validar el formulario completo
    private var formularioValido: Bool {
        conceptoValido && cantidadValida
    }

    // Enviar colaboración por WhatsApp
    func enviarWhatsApp() {
        guard formularioValido else { return }

        let numeroTelefono = "522225640303"
        let mensaje = "Quiero colaborar con \(concepto) en \(cantidad) cantidad"

        guard let mensajeCodificado = mensaje.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://wa.me/\(numeroTelefono)?text=\(mensajeCodificado)") else {
            return
        }

        UIApplication.shared.open(url)
    }

    // Instrucciones por voz
    private func reproducirInstrucciones() {
        guard sonidoOrientativo else { return }

        let instrucciones = """
        Estás en la sección de colaboraciones de Cáritas.
        Primero, escribe el concepto de tu colaboración.
        Después, indica la cantidad que deseas aportar. Esta debe ser un número mayor que cero.
        Cuando termines, toca el botón Enviar para compartir tu colaboración por WhatsApp.
        """

        VozManager.shared.hablar(instrucciones, pantalla: identificadorPantalla)
        instruccionesLeidas = true
    }

    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()

            VStack(spacing: 15) {
                Text("Colaboraciones")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.blue))
                    .shadow(color: .gray.opacity(0.3), radius: 5, x: 0, y: 3)
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 20) {
                    Text("Concepto:")
                        .fontWeight(.semibold)

                    TextField("", text: $concepto)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)

                    Text("Cantidad:")
                        .fontWeight(.semibold)

                    TextField("", text: $cantidad)
                        .keyboardType(.decimalPad)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)

                    Spacer()

                    Button(action: {
                        enviarWhatsApp()
                    }) {
                        Text("Enviar")
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Capsule().fill(Color(.systemGray5)))
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                    }
                    .disabled(!formularioValido)
                    .opacity(formularioValido ? 1 : 0.5)
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                .padding(.horizontal)

                // Barra inferior de navegación
                HStack(spacing: 20) {
                    Button("Volver") {
                        dismiss()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)

                    Link(destination: URL(string: "tel:2221234567")!) {
                        HStack(spacing: 8) {
                            Image(systemName: "phone.fill")
                            Text("Llamar")
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .foregroundColor(.black)
                        .shadow(radius: 15)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if !instruccionesLeidas {
                reproducirInstrucciones()
            }
        }
        .onDisappear {
            VozManager.shared.detenerAlSalir(pantalla: identificadorPantalla)
        }
        .onChange(of: sonidoOrientativo) { _, nuevoValor in
            if nuevoValor {
                reproducirInstrucciones()
            } else {
                VozManager.shared.detener()
            }
        }
    }
}

#Preview {
    QuieroColaborarView()
}
