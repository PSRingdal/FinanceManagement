type SummaryCardProps = {
  title: string
  amount: string
}

export default function SummaryCard(props: SummaryCardProps) {

  return(
      <div className="summary-card">
        <h3 className="summary-card-title">{props.title}</h3>
        <p className="summary-card-amount">{props.amount}</p>
      </div>
  )
}
