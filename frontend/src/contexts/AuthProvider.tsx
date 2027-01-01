import { useState, useEffect} from 'react';
import type { ReactNode } from "react";
import { AuthContext  } from "./AuthContext";
import type { User } from "./AuthContext";


export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null)
  const [isLoading, setIsLoading] = useState<boolean>(true)

  useEffect(() => {
    async function fetchCurrentUser() {
    try {
    const response = await fetch("http://localhost:3000/me", {
      method: "GET",
      credentials: "include"})
      const data = await response.json()
      if (response.ok) {
        setUser(data.user)
      } else
        setUser(null)
    }catch(error){
      console.error(error)
    } finally {
      setIsLoading(false)
    }}
    fetchCurrentUser()

  },[])

  async function logout() {
    const csrfResponse = await fetch("http://localhost:3000/csrf_token", {
    method: "GET",
    credentials: "include"
  })
    const csrfData = await csrfResponse.json();

    const response = await fetch("http://localhost:3000/users/sign_out", {
      method: "DELETE",
      headers:  {"Content-Type": "application/json", "X-CSRF-Token": csrfData.csrf_token},
      credentials: "include"
    })
    if (response.ok) {
      setUser(null)
      }
    }

  return(
    <AuthContext value={{user, isLoading, setUser, logout }}>
      {children}
    </AuthContext>
  )
}
