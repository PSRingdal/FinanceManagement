import DashboardHeader from "../components/dashboard/DashboardHeader";
import SummaryCards from "../components/dashboard/SummaryCards";
import RecentTransactions from "../components/dashboard/RecentTransactions";

export default function Dashboard() {
  return(
    <>
      <DashboardHeader/>
      <SummaryCards/>
      <section className="dashboard-charts">
        <div className="cash-flow-card">
          <h2>Cash Flow Overview</h2>

        </div>
        <div className="expense-breakdown-card">
          <h2>Expense Breakdown</h2>
        </div>
      </section>
      <RecentTransactions/>
    </>
  )
}
