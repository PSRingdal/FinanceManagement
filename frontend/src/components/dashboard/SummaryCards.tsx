import SummaryCard from "./SummaryCard";
export default function SummaryCards() {

  return(
    <section  className="summary-cards">
      <SummaryCard
        title="Total Balance"
        amount="£24,875.00"
      />
      <SummaryCard
        title="Monthly Income"
        amount="£4,200.00"
      />
      <SummaryCard
        title="Monthly Expenses"
        amount="£2,150.00"
      />
      <SummaryCard
        title="Total Savings"
        amount="£12,000.00"
      />
    </section>

  )
}
