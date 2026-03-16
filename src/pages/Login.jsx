import React, { useState } from 'react'
import { useAuth } from '../auth/AuthProvider'

export default function Login(){
  const { supabase } = useAuth()
  const [email,setEmail] = useState('')
  const [message,setMessage] = useState('')
  const handle = async (e)=>{
    e.preventDefault()
    const { error } = await supabase.auth.signInWithOtp({ email })
    if(error) setMessage(error.message)
    else setMessage('Check your email for a login link')
  }
  return (
    <div className="max-w-md mx-auto mt-20 bg-white p-6 rounded shadow">
      <h2 className="text-xl font-bold mb-4">Sign in</h2>
      <form onSubmit={handle}>
        <input className="w-full border p-2 mb-2" value={email} onChange={e=>setEmail(e.target.value)} placeholder="Email" />
        <button className="w-full bg-blue-600 text-white p-2">Send magic link</button>
      </form>
      {message && <p className="mt-2">{message}</p>}
    </div>
  )
}
