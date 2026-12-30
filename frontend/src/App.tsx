import { Routes, Route } from "react-router"
import { useNavigate } from "react-router"
import './App.css'
import Login from './pages/Login'
import SignUp from './pages/SignUp'
import Dashboard from './pages/Dashboard'
import ProtectedRoute from "./ProtectedRoute";


export default function App() {
  const navigate = useNavigate()

  function handleLoginSuccess() {
    navigate("/dashboard")
  }

  return(
    <Routes>
      <Route path="/login" element={<Login onSuccess={handleLoginSuccess} />}/>
      <Route path="/signup" element={<SignUp />} />
      <Route path="/dashboard" element={
      <ProtectedRoute>
        <Dashboard />
      </ProtectedRoute>
      }/>
    </Routes>
  )
}
