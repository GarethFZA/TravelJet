import React from 'react'

export default function Dashboard(){
  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Dashboard</h1>
      <div className="grid grid-cols-4 gap-4">
        <div className="bg-white p-4 rounded shadow">Orders Today<br/><strong>--</strong></div>
        <div className="bg-white p-4 rounded shadow">Orders This Month<br/><strong>--</strong></div>
        <div className="bg-white p-4 rounded shadow">Tickets Today<br/><strong>--</strong></div>
        <div className="bg-white p-4 rounded shadow">Tickets This Month<br/><strong>--</strong></div>
      </div>
    </div>
  )
}
