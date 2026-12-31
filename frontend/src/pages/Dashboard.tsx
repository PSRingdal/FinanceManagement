import DashboardHeader from "../components/dashboard/DashboardHeader";
import SummaryCards from "../components/dashboard/SummaryCards";
import RecentTransactions from "../components/dashboard/RecentTransactions";
import CashFlowChart from "../components/dashboard/CashFlowChart";
import ExpenseBreakdown from "../components/dashboard/ExpenseBreakdown";

export default function Dashboard() {
  return(
    <>
      <DashboardHeader/>
      <SummaryCards/>
      <section className="dashboard-charts">
        <div className="cash-flow-card">
        <CashFlowChart/>
        </div>
        <div className="expense-breakdown-card">
          <ExpenseBreakdown/>
        </div>
      </section>
      <RecentTransactions/>
    </>
  )
}
