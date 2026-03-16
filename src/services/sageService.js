import axios from 'axios'

// Minimal Sage Accounting integration stub
const sageClient = axios.create({
  baseURL: import.meta.env.VITE_SAGE_API_URL || import.meta.env.SAGE_API_URL
})

export async function exportInvoiceToSage(invoice, credentials){
  // Server-side job should call Sage APIs using credentials from secure storage.
  const res = await sageClient.post('/invoices', invoice, { auth: credentials })
  return res.data
}

export default { exportInvoiceToSage }
