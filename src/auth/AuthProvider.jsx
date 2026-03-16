import React, { createContext, useContext, useEffect, useState } from 'react'
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY
export const supabase = createClient(supabaseUrl, supabaseAnonKey)

const AuthContext = createContext()
export function AuthProvider({ children }){
  const [user, setUser] = useState(null)
  useEffect(()=>{
    const s = supabase.auth.onAuthStateChange((event, session)=>{
      setUser(session?.user ?? null)
    })
    // fetch current
    supabase.auth.getSession().then(({data})=> setUser(data.session?.user ?? null))
    return () => s.subscription.unsubscribe()
  },[])

  return (
    <AuthContext.Provider value={{ user, supabase }}>
      {children}
    </AuthContext.Provider>
  )
}
export const useAuth = ()=> useContext(AuthContext)
