import { Link } from "react-router";

export default function RecentTransactions() {
  return(
  <section className="recent-transactions">
    <div>
      <h2>Recent Transactions</h2>
    </div>
    <ul>
      <li className="transaction-header transaction-header-label">
        <div>Description</div>
        <div>Category</div>
        <div>Date</div>
        <div>Amount</div>

      </li>
      <li className="transaction-row">
        <div className="transaction-description">Salary</div>
        <div className="transaction-category">Income</div>
        <div className="transaction-date">30 Dec 2026</div>
        <div className="transaction-amount income-amount">+£3,500.00</div>
      </li>
      <li className="transaction-row">
        <div className="transaction-description">Grocery Store</div>
        <div className="transaction-category">Groceries</div>
        <div className="transaction-date">29 Dec 2026</div>
        <div className="transaction-amount">-£45.80</div>
      </li>
    </ul>
    <Link to="/transactions" className="view-all-transactions">View all transactions </Link>
  </section>
  )
}
