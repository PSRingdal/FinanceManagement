import { useState, useEffect } from "react";
import { Navigate } from "react-router";
import type { ReactNode } from "react";

export default function ProtectedRoute({ children }: { children: ReactNode }) {
  const [isLoading, setIsLoading] = useState(true)
  const [isAuthenticated, setIsAuthenticated] = useState(false)

  useEffect(() => {
    async function checkAuthentication() {
      try {
        const response = await fetch("http://localhost:3000/me", {
        method: "GET",
        credentials: "include"
      })
        if (response.ok) {
          setIsAuthenticated(true)
        }
      } catch(error) {
        console.error(error)
        setIsAuthenticated(false)
      } finally {
        setIsLoading(false)
      }
    }
    checkAuthentication()
  }, [])

    if (isLoading) {
    return <h1>Checking authentication...</h1>
    }

    if (isAuthenticated === false) {
    return <Navigate to="/login" replace />
    }

    return children
}
