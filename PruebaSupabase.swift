//
//  PruebaSupabase.swift
//  caritaap2.0
//
//  Created by Rafael Veana Hernández on 18/10/26.
//

import SwiftUI
import Supabase
import PostgREST

struct PruebaSupabase: View {
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Prueba de Supabase")
                .font(.title)
            
            Button("Consultar servicios") {
                Task {
                    await probarConexion()
                }
            }
        }
        .padding()
    }
}

func probarConexion() async {
    do {
        let respuesta = try await SupabaseManager.shared.client
            .from("servicio")
            .select()
            .limit(5)
            .execute()
        
        let datos = String(data: respuesta.data, encoding: .utf8) ?? ""
        
        print("Datos recibidos de Supabase:")
        print(datos)
        
    } catch {
        print("Error al conectar con Supabase:")
        print(error.localizedDescription)
    }
}
