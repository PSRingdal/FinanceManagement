import { Bar, BarChart , Tooltip, XAxis, YAxis,  ResponsiveContainer  } from 'recharts';
import type { BankAccount } from "../../api/bankAccounts";


type CategoryExpense = {
  category: string
  amount: number
}

const expenseData: CategoryExpense[] = [
  { category: "Housing", amount: 1200 },
  { category: "Groceries", amount: 450 },
  { category: "Transport", amount: 200 },
  { category: "Entertainment", amount: 150 }
]
const compactCurrencyFormatter = new Intl.NumberFormat("en-GB", {style: "currency", currency: "GBP", notation: "compact", maximumFractionDigits: 1,});

export default function ExpenseBreakdown(props :{ accounts: BankAccount[] }) {
  const accounts = props.accounts
  const currencyFormatter = new Intl.NumberFormat("en-GB", { style: "currency", currency: accounts[0]?.currency ?? "GBP"})

  return(
    expenseData.length === 0 ? (
      <div className='expense-data-empty-state'>
      <h2>No expense data yet</h2>
      </div>) :(
    <ResponsiveContainer width="100%" height={300} >
      <BarChart layout="vertical" data={expenseData}>
        <XAxis type="number" tickFormatter={(value) => typeof value === 'number' ? compactCurrencyFormatter.format(value) : String(value) } />
        <YAxis type="category" dataKey="category" width={100} />
        <Bar dataKey="amount" fill="#00F0E1"/>
        <Tooltip formatter={(value) => typeof value === 'number' ? currencyFormatter.format(value) : String(value) }/>
      </BarChart>
    </ResponsiveContainer>
    )
  )
}
