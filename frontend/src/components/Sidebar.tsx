import { NavLink } from "react-router";
import { LayoutDashboard , ArrowLeftRight, Landmark, Tags, Settings } from 'lucide-react';
import { useAuth } from "../contexts/useAuth";


export default function Sidebar() {
  const { logout } = useAuth()
  return(
    <nav className="sidebar">
      <div className="sidebar-brand">
        <h1>Finora</h1>
      </div>
      <ul>
        <li><NavLink to="/dashboard" end> <LayoutDashboard /> Dashboard</NavLink></li>
        <li><NavLink to="/transactions" end> <ArrowLeftRight /> Transactions</NavLink></li>
        <li><NavLink to="/bank-accounts" end> <Landmark /> Bank Accounts</NavLink></li>
        <li><NavLink to="/categories" end> <Tags /> Categories</NavLink></li>
        <li><NavLink to="/settings" end> <Settings /> Settings</NavLink></li>
      </ul>
      <button onClick={logout}>Logout</button>
    </nav>
  )

}
