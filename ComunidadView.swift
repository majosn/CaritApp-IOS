//
//  ComunidadView.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//


import SwiftUI

struct ComunidadView: View {

    @Environment(\.dismiss) var dismiss

    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    @State private var instruccionesLeidas = false

    private let identificadorPantalla = "comunidad"

    private let instrucciones = """
    Estás en la sección de Comunidad y apoyo.
    Aquí encontrarás dos opciones.
    Estancias, el botón rosa de la izquierda.
    Y Bazar, el botón verde de la derecha.
    Selecciona la opción que necesites para consultar las ubicaciones disponibles.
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

                // Opciones principales

                HStack(spacing: 16) {

                    // BOTÓN 1: Estancias

                    NavigationLink(destination: EstanciasUbiView()) {

                        VStack {

                            ZStack {

                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.pink)
                                    .frame(width: 130, height: 130)

                                Image("estancias")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                            }

                            Text("Estancias")
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    // BOTÓN 2: Bazar

                    NavigationLink(destination: BazarUbiView()) {

                        VStack {

                            ZStack {

                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.green)
                                    .frame(width: 130, height: 130)

                                Image("bazar")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                            }

                            Text("Bazar")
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

        // MARK: - Voz orientativa

        .onAppear {

            if !instruccionesLeidas {

                instruccionesLeidas = true

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: identificadorPantalla
                )
            }
        }

        .onDisappear {

            VozManager.shared.detenerAlSalir(
                pantalla: identificadorPantalla
            )
        }

        // MARK: - Interruptor de sonido

        .onChange(of: sonidoOrientativo) { _, nuevoValor in

            if nuevoValor {

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: identificadorPantalla
                )

            } else {

                VozManager.shared.detener()
            }
        }
    }
}

#Preview {
    NavigationStack {
        ComunidadView()
    }
}
