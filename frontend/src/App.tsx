import { Routes, Route } from "react-router"
import { useNavigate } from "react-router"
import './App.css'
import Login from './pages/Login'
import SignUp from './pages/SignUp'
import Dashboard from './pages/Dashboard'
import ProtectedRoute from "./ProtectedRoute";
import DashboardLayout from "./components/DashboardLayout"
import { AuthProvider} from "./contexts/AuthProvider";
export default function App() {
  const navigate = useNavigate()

  function handleLoginSuccess() {
    navigate("/dashboard")
  }

  return (
    <AuthProvider>
      <Routes>
        <Route path="/login" element={<Login onSuccess={handleLoginSuccess} />} />
        <Route path="/signup" element={<SignUp />} />

        <Route element={
          <ProtectedRoute>
            <DashboardLayout />
          </ProtectedRoute>
        }>
          <Route path="/dashboard" element={<Dashboard />} />
        </Route>
      </Routes>
    </AuthProvider>
  )
}
