import { Legend, Bar, BarChart , Tooltip, XAxis, YAxis,  ResponsiveContainer  } from 'recharts';
import type { BankAccount } from "../../api/bankAccounts";

type CashFlowData = {
  month: string
  income: number
  expenses: number
}

const cashFlowData: CashFlowData[] = [
  { month: "July", income: 3800, expenses: 2400 },
  { month: "August", income: 4100, expenses: 2600 },
  { month: "September", income: 3900, expenses: 2300 },
  { month: "October", income: 4200, expenses: 2400 },
  { month: "November", income: 4000, expenses: 2200 },
  { month: "December", income: 4200, expenses: 2150 }
]

const compactCurrencyFormatter = new Intl.NumberFormat("en-GB", {style: "currency", currency: "GBP", notation: "compact", maximumFractionDigits: 1,});
const tooltipOrder = ["Income", "Expenses"];



export default function CashFlowChart(props:{ accounts: BankAccount[] }) {
  const accounts = props.accounts
  const currencyFormatter = new Intl.NumberFormat("en-GB", { style: "currency", currency: accounts[0]?.currency ?? "GBP" })


  return(
    cashFlowData.length === 0 ? (
    <div className='cash-flow-empty-state'>
       <h2>No cash flow data yet</h2>
       <p>Import a bank statement to see your income and expenses over time</p>
    </div>
    ) : (
    <ResponsiveContainer width="100%" height={300} >
      <BarChart data={cashFlowData}>
        <XAxis dataKey="month"/>
        <YAxis tickFormatter={(value) => typeof value === 'number' ? compactCurrencyFormatter.format(value) : String(value) }/>
        <Bar dataKey="income" fill="#00F0E1" name="Income"/>
        <Bar dataKey="expenses" fill="#C7C6C5" name="Expenses"/>
        <Tooltip
        formatter={(value) => typeof value === 'number' ? currencyFormatter.format(value) : String(value) }
        itemSorter={(item) => tooltipOrder.indexOf(String(item.name))}
        />
        <Legend itemSorter={null} />
      </BarChart>
    </ResponsiveContainer>
    )
  )

}
