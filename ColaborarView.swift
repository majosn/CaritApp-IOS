//
//  ColaborarView.swift
//  caritaap2.0
//
//  Created by Rafael Veana Hernández on 29/11/26.
//


import SwiftUI
import UIKit

struct ColaborarView: View {
    @Environment(\.dismiss) var dismiss

    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true
    @State private var instruccionesLeidas = false

    private let identificadorPantalla = "colaborar"

    // Abrir WhatsApp para solicitar información sobre voluntariado
    private func contactarVoluntariado() {
        let numeroTelefono = "522225640303"

        let mensaje = "Hola, me interesa participar como voluntario(a) en Cáritas Puebla. ¿Podrían proporcionarme información sobre cómo colaborar?"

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
        Estás en la sección Quiero colaborar.
        Aquí encontrarás dos opciones.
        Donaciones, para realizar una aportación a Cáritas.
        Voluntariado, para comunicarte por WhatsApp y conocer cómo puedes participar.
        Selecciona la opción que prefieras.
        """

        VozManager.shared.hablar(
            instrucciones,
            pantalla: identificadorPantalla
        )

        instruccionesLeidas = true
    }

    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()

            VStack {
                // Interruptor de sonido
                HStack {
                    Spacer()

                    Toggle("Sonido Orientativo", isOn: $sonidoOrientativo)
                        .fixedSize()
                        .padding(8)
                        .background(Capsule().fill(Color.white))
                        .padding(.trailing)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                }

                Spacer()

                HStack(spacing: 16) {
                    // OPCIÓN 1: DONACIONES
                    NavigationLink(destination: QuieroColaborarView()) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.blue)
                                    .frame(width: 130, height: 130)

                                Image(systemName: "heart.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 75, height: 75)
                                    .foregroundColor(.white)
                            }

                            Text("Donaciones")
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    // OPCIÓN 2: VOLUNTARIADO
                    Button(action: {
                        contactarVoluntariado()
                    }) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.green)
                                    .frame(width: 130, height: 130)

                                Image(systemName: "person.2.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 85, height: 75)
                                    .foregroundColor(.white)
                            }

                            Text("Voluntariado")
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }
                }

                Spacer()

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
                        .shadow(color: .gray.opacity(0.3), radius: 5)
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
    NavigationStack {
        ColaborarView()
    }
}
