//
//  SupabaseManager.swift
//  caritaap2.0
//
//  Created by Rafael Veana Hernández on 18/10/26.
//

import Foundation
import Supabase

class SupabaseManager {
    
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://kjmymmwieccjchegqtpj.supabase.co")!,
            supabaseKey: "sb_publishable_DET8f4RjgJwIUTmA2wdKBA_V3zPqtVR"
        )
    }
}


