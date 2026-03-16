import React from 'react'
import { Routes, Route, Navigate } from 'react-router-dom'
import Login from './pages/Login'
import Dashboard from './pages/Dashboard'
import Orders from './pages/Orders'
import Customers from './pages/Customers'
import Invoices from './pages/Invoices'
import Nav from './components/Nav'
import { useAuth } from './auth/AuthProvider'

export default function App(){
  const { user } = useAuth()
  if(!user) return <Routes><Route path="/*" element={<Login/>} /></Routes>
  return (
    <div className="min-h-screen">
      <Nav />
      <main className="p-4">
        <Routes>
          <Route path="/" element={<Dashboard/>} />
          <Route path="/orders" element={<Orders/>} />
          <Route path="/customers" element={<Customers/>} />
          <Route path="/invoices" element={<Invoices/>} />
          <Route path="*" element={<Navigate to="/" />} />
        </Routes>
      </main>
    </div>
  )
}
