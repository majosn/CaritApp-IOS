//
//  AlimentoView.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//


import SwiftUI

struct AlimentoView: View {
    @Environment(\.dismiss) var dismiss // Permite regresar atrás
    @State private var sonidoOrientativo = false
    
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
                
                // Contenedor Principal (Cuadrícula 2x2)
                VStack(spacing: 16) {
                    
                    
                    HStack(spacing: 16) {
                        
                        // 🔗 BOTÓN 1: despensas
                        NavigationLink(destination: DespensasUbiView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.yellow)
                                        .frame(width: 130, height: 130)
                                    
                                    Image("despensas")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }
                                Text("Despensas")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
                        
                        // 🔗 BOTÓN 2: ALIMENTO
                        NavigationLink(destination: ComedorUbiView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.green)
                                        .frame(width: 130, height: 130)
                                    
                                    Image("comedor")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }
                                Text("Palafox Comedor")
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
                        
                        // 🔗 BOTÓN 3: Comidas
                        NavigationLink(destination: ComidasCalientesUbiView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.red)
                                        .frame(width: 130, height: 130)
                                    
                                    Image("comidas")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }
                                Text("Comidas Calientes")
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
                .padding(.bottom)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    AlimentoView()
}
