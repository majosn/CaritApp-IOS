//
//  Frame2View.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//

import SwiftUI

struct Frame2View: View {

    @Environment(\.dismiss) var dismiss

    // Configuración compartida del sonido.
    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    // Evitar repetir las instrucciones al regresar.
    @State private var instruccionesLeidas = false

    // Instrucciones de esta pantalla.
    private let instrucciones = """
    Si quieres apoyar a Cáritas, toca el botón azul, Quiero colaborar.
    Si estás en busca de un servicio, toca el botón rojo, Recibir ayuda.
    """

    var body: some View {

        ZStack {

            Color(.systemGray6)
                .ignoresSafeArea()

            VStack {

                // Switch Superior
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

                    // BOTÓN 1: QUIERO COLABORAR
                    NavigationLink(destination: QuieroColaborarView()) {

                        VStack {

                            ZStack {

                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.blue)
                                    .frame(width: 130, height: 130)

                                Image("colaborar")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                            }

                            Text("Quiero colaborar")
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    // BOTÓN 2: RECIBIR AYUDA
                    NavigationLink(destination: RecibirAyudaView()) {

                        VStack {

                            ZStack {

                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.pink)
                                    .frame(width: 130, height: 130)

                                Image("ayuda")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                            }

                            Text("Recibir ayuda")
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

                // Barra Inferior de Navegación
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

        // Leer instrucciones al entrar por primera vez.
        .onAppear {

            if !instruccionesLeidas {

                instruccionesLeidas = true

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: "frame2"
                )
            }
        }

        // Detener únicamente la voz de Frame2 al salir.
        .onDisappear {
            VozManager.shared.detenerAlSalir(pantalla: "frame2")
        }

        // Controlar el interruptor.
        .onChange(of: sonidoOrientativo) { _, nuevoValor in

            if nuevoValor {

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: "frame2"
                )

            } else {

                VozManager.shared.detener()
            }
        }
    }
}

#Preview {
    Frame2View()
}
