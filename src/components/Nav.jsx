import React from 'react'
import { Link } from 'react-router-dom'
import { useAuth } from '../auth/AuthProvider'

export default function Nav(){
  const { user, supabase } = useAuth()
  const logout = async ()=>{ await supabase.auth.signOut() }
  return (
    <nav className="bg-white shadow">
      <div className="max-w-7xl mx-auto px-4 py-3 flex justify-between">
        <div className="flex space-x-4">
          <Link to="/" className="font-bold">TravelJet</Link>
          <Link to="/orders">Orders</Link>
          <Link to="/customers">Customers</Link>
          <Link to="/invoices">Invoices</Link>
        </div>
        <div>
          {user ? <button onClick={logout} className="text-sm">Sign out</button> : <Link to="/login">Sign in</Link>}
        </div>
      </div>
    </nav>
  )
}
