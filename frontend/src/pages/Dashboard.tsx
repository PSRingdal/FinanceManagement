import DashboardHeader from "../components/dashboard/DashboardHeader";
import SummaryCards from "../components/dashboard/SummaryCards";
import RecentTransactions from "../components/dashboard/RecentTransactions";
import CashFlowChart from "../components/dashboard/CashFlowChart";
import ExpenseBreakdown from "../components/dashboard/ExpenseBreakdown";
import { useState, useEffect  } from "react";
import type { BankAccount } from "../api/bankAccounts";
import { fetchBankAccounts } from "../api/bankAccounts"


export default function Dashboard() {

  const [bankAccounts, setBankAccounts] = useState<BankAccount[]>([])
  const [isLoading, setIsLoading] = useState<boolean>(true)
  const [error, setError] = useState<string | null>(null);

  useEffect(()=> {

    async function loadBankAccounts() {
      try {
      const accounts = await fetchBankAccounts()
      setBankAccounts(accounts)
    }catch(error) {
      console.error(error)
      setError("Failed to load your bank accounts. Please try again.")
    } finally {
      setIsLoading(false)
    }
    }
    loadBankAccounts()
  }, [])

  if (isLoading) {
    return <p>Loading your bank accounts...</p>;
  } else if (error)
    return <p>{error}</p>
    else if (bankAccounts.length === 0) {
    return <p>You haven't added any bank accounts yet.</p>;
  }
  return(
    <>
      <DashboardHeader/>
      <SummaryCards/>
      <section className="dashboard-charts">
        <div className="cash-flow-card">
        <CashFlowChart
        accounts={bankAccounts}
        />
        </div>
        <div className="expense-breakdown-card">
          <ExpenseBreakdown
          accounts={bankAccounts}
          />
        </div>
      </section>
      <RecentTransactions/>
    </>
  )
}
