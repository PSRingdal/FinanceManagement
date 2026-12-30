export default function DashboardHeader() {
  return(
    <header className="dashboard-header">
      <div className="dashboard-header-top">
        <input type="search" placeholder="Search transactions, accounts..." className="dashboard-search"/>
      </div>

      <div className="dashboard-header-welcome">
        <h1 className="dashboard-welcome-title">Welcome back</h1>
        <button className="dashboard-import-button">Import Statement</button>
      </div>
    </header>
  )

}
