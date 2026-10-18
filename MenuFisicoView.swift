//
//  MenuFisicoView.swift
//  caritaap2.0
//
//  Created by Alumno on 02/10/26.
//


import SwiftUI

struct MenuFisicoView: View {
    @Environment(\.dismiss) var dismiss // Permite regresar atrás
    @State private var sonidoOrientativo = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea() // 🎨 COLOR DE FONDO
            
            VStack {
                
                // Switch Superior
                HStack {
                    Spacer()
                    // ✏️ CAMBIAR TEXTO DEL TOGGLE
                    Toggle("Sonido Orientativo", isOn: $sonidoOrientativo)
                        .fixedSize()
                        .padding(8)
                        .background(Capsule().fill(Color.white))
                        .padding(.trailing)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                }
                
                Spacer()
                
                // Botones Principales
                HStack(spacing: 16) {
                    // 🔗 BOTÓN 1: Consultas
                    NavigationLink(destination: MenuConsultasView()){
                        VStack {
                            ZStack {
                                // 🎨 COLOR DEL CUADRO
                                RoundedRectangle(cornerRadius: 20).fill(Color.teal)
                                    .frame(width: 130, height: 130)
                                // ✏️ ICONO Y SU COLOR
                                Image("consultas")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                            }
                            Text("Consultas") // ✏️ TEXTO
                                .fontWeight(.bold)
                                .foregroundColor(.gray) // 🎨 COLOR TEXTO
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }
                    
                    // 🔗 BOTÓN 2: Banco meds
                    NavigationLink(destination: BancoMedUbiView()){
                        VStack {
                            ZStack {
                                // 🎨 COLOR DEL CUADRO
                                RoundedRectangle(cornerRadius: 20).fill(Color.purple)
                                    .frame(width: 130, height: 130)
                                // ✏️ ICONO
                                Image("medicamentos")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                            }
                            Text("Banco de medicamentos") // ✏️ TEXTO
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
                
                // Barra Inferior de Navegación (Centrada y bonita)
                HStack(spacing: 20) {
                    Button("Volver") {
                        dismiss()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)
                    
                    Link(destination: URL(string: "tel:2221234567")!) { // 🔗 CAMBIAR TELÉFONO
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
    }
}

#Preview {
    MenuFisicoView()
}

