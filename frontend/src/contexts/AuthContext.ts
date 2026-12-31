import { createContext} from 'react';

export type User = {
  id: number
  name: string
  email: string
}

export type AuthContextType  = {
  user:  User | null
  isLoading: boolean
  setUser: (user: User | null) => void
  logout: () => Promise<void>
}
export const AuthContext = createContext<AuthContextType | null>(null)
