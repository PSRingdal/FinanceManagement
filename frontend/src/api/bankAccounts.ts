export type BankAccount = {
  id: number
  name:string
  bank_name:string
  currency:string
  account_type: "current"|"savings"|"joint"
}


export async function fetchBankAccounts():Promise<BankAccount[]> {
  const response = await fetch("http://localhost:3000/bank_accounts", {
    method: "GET",
    credentials: "include"
  })
    if (!response.ok) {
      throw new Error("Failed to fetch bank accounts");
    }
    const data = await response.json()

    return(
      data.bank_accounts
    )
}
