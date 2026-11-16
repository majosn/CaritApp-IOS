//
//  SaludView.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//

import SwiftUI

struct SaludView: View {

    @Environment(\.dismiss) var dismiss

    // El ajuste se comparte con las demás pantallas y se conserva.
    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    // Evita repetir automáticamente las instrucciones al regresar.
    @State private var instruccionesLeidas = false

    // Instrucciones de esta pantalla.
    private let instrucciones = """
    Estás en la sección de Salud.
    Aquí puedes elegir entre tres opciones:
    Emocional, el botón color verde azulado de arriba a la izquierda.
    Física, el botón color azul de arriba a la derecha.
    O Espiritual, el botón morado de abajo.
    Selecciona la opción que necesites.
    """

    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()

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

                VStack(spacing: 16) {

                    HStack(spacing: 16) {

                        // BOTÓN 1: Emocional
                        NavigationLink(destination: EmocionalUbiView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.teal)
                                        .frame(width: 130, height: 130)

                                    Image("emocional")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }

                                Text("Emocional")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }

                        // BOTÓN 2: Física
                        NavigationLink(destination: MenuFisicoView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.indigo)
                                        .frame(width: 130, height: 130)

                                    Image("fisica")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }

                                Text("Fisica")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
                    }

                    HStack(spacing: 16) {

                        // BOTÓN 3: Espiritual
                        NavigationLink(destination: EspiritualUbiView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.purple)
                                        .frame(width: 130, height: 130)

                                    Image("espiritual")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }

                                Text("Espiritual")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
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

        // Leer las instrucciones al entrar a Salud.
        .onAppear {
            if !instruccionesLeidas {
                instruccionesLeidas = true

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: "salud"
                )
            }
        }

        // Detener la voz al salir de esta pantalla.
        .onDisappear {
            VozManager.shared.detenerAlSalir(pantalla: "salud")
        }

        // Controlar el interruptor de Sonido Orientativo.
        .onChange(of: sonidoOrientativo) { _, nuevoValor in

            if nuevoValor {
                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: "salud"
                )
            } else {
                VozManager.shared.detener()
            }
        }
    }
}

#Preview {
    SaludView()
}
