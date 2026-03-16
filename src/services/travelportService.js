import axios from 'axios'

// Minimal Travelport integration service stub
// Background job (server side) should call the Travelport API every 15 minutes

const travelportClient = axios.create({
  baseURL: import.meta.env.VITE_TRAVELPORT_API_URL || import.meta.env.TRAVELPORT_API_URL
})

export async function fetchBookings(credentials){
  // credentials should be provided by server process (never from browser)
  // This is a client-side stub; implement background worker to call Travelport and upsert to Supabase.
  const res = await travelportClient.get('/bookings', { auth: credentials })
  return res.data
}

export default { fetchBookings }
