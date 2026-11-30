//
//  DespensaSolicitarView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//





import SwiftUI
import UIKit

struct DespensaSolicitarView: View {

    @State private var nombre = ""
    @State private var peso = ""
    @State private var edad = ""

    @Environment(\.dismiss) var dismiss
    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true
    @State private var instruccionesLeidas = false

    private let identificadorPantalla = "despensaSolicitar"

    // MARK: - Validaciones

    private var nombreValido: Bool {
        !nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var pesoValido: Bool {
        let pesoNormalizado = peso.replacingOccurrences(of: ",", with: ".")

        guard let valor = Double(pesoNormalizado) else {
            return false
        }

        return valor > 0
    }

    private var edadValida: Bool {
        guard let valor = Int(edad) else {
            return false
        }

        return (1...120).contains(valor)
    }

    private var formularioValido: Bool {
        nombreValido && pesoValido && edadValida
    }

    // MARK: - Enviar solicitud por WhatsApp

    func enviarWhatsApp() {
        guard formularioValido else { return }

        let numeroTelefono = "522225640303"

        let mensaje = "Solicitud de despensa, nombre: \(nombre), peso: \(peso), edad: \(edad)"

        guard let mensajeCodificado = mensaje.addingPercentEncoding(
            withAllowedCharacters: .urlQueryAllowed
        ),
        let url = URL(
            string: "https://wa.me/\(numeroTelefono)?text=\(mensajeCodificado)"
        ) else {
            return
        }

        UIApplication.shared.open(url)
    }

    // MARK: - Instrucciones por voz

    private func reproducirInstrucciones() {
        guard sonidoOrientativo else { return }

        let instrucciones = """
        Estás en la sección para solicitar despensas.
        Completa los campos con tu nombre completo, tu peso y tu edad.
        El peso debe ser un número mayor que cero y la edad debe estar entre 1 y 120 años.
        Cuando termines, toca el botón Enviar para mandar tu solicitud por WhatsApp.
        """

        VozManager.shared.hablar(
            instrucciones,
            pantalla: identificadorPantalla
        )

        instruccionesLeidas = true
    }

    // MARK: - Interfaz

    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()

            VStack(spacing: 15) {
                Text("Despensas")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.yellow)
                    )
                    .shadow(
                        color: .gray.opacity(0.3),
                        radius: 5,
                        x: 0,
                        y: 3
                    )
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 20) {
                    Text("Nombre completo:")
                        .fontWeight(.semibold)

                    TextField("", text: $nombre)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)

                    Text("Peso:")
                        .fontWeight(.semibold)

                    TextField("", text: $peso)
                        .keyboardType(.decimalPad)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)

                    Text("Edad:")
                        .fontWeight(.semibold)

                    TextField("", text: $edad)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                        .onChange(of: edad) { _, nuevoValor in
                            edad = String(nuevoValor.filter { $0.isNumber })
                        }

                    Spacer()

                    Button(action: {
                        enviarWhatsApp()
                    }) {
                        Text("Enviar")
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                Capsule().fill(Color(.systemGray5))
                            )
                            .shadow(
                                color: .gray.opacity(0.3),
                                radius: 5
                            )
                    }
                    .disabled(!formularioValido)
                    .opacity(formularioValido ? 1 : 0.5)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                )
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

        // MARK: - Voz orientativa

        .onAppear {
            if !instruccionesLeidas {
                reproducirInstrucciones()
            }
        }
        .onDisappear {
            VozManager.shared.detenerAlSalir(
                pantalla: identificadorPantalla
            )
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
    DespensaSolicitarView()
}
