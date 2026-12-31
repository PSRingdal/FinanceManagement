import { Navigate } from "react-router";
import type { ReactNode } from "react";
import { useAuth } from "./contexts/useAuth";

export default function ProtectedRoute({ children }: { children: ReactNode }) {
  const { user, isLoading } = useAuth();

    if (isLoading) {
    return <h1>Checking authentication...</h1>
    }

    if (user === null) {
    return <Navigate to="/login" replace />
    }

    return children
}
