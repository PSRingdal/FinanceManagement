import { Link } from "react-router";
import { useAuth } from "../contexts/useAuth";



export default function Login(props: { onSuccess: () => void }) {
  const { setUser } = useAuth();


  async function handleLogin(formData: FormData) {
    const email = formData.get("email")
    const password = formData.get("password")
    if (typeof email !== "string" || typeof password !== "string") {
      return
    }

  const csrfResponse = await fetch("http://localhost:3000/csrf_token", {
    method: "GET",
    credentials: "include"
  })
    const csrfData = await csrfResponse.json();
    console.log(csrfData)


  const response = await fetch("http://localhost:3000/users/sign_in", {
    method: "POST",
    headers:  {"Content-Type": "application/json", "X-CSRF-Token": csrfData.csrf_token},
    body: JSON.stringify ({user:{ "email": email, "password": password}}),
    credentials: "include"
  })
    const data = await response.json();
    console.log(data)
    if (response.ok) {
      setUser(data.user);
      props.onSuccess()
    }
  }

  return(
    <main>
      <form action={handleLogin}>
        <h1>Welcome back</h1>
        <label>
          Email
          <input name="email" type="email" id="email" placeholder="test@mail.com" required />
        </label>
        <label>
          Password
          <input name="password" type="password" id="password" placeholder="*******" required />
        </label>
        <button type="submit">Login</button>
        <Link to="/signup">Sign up</Link>
      </form>
    </main>
  )
}
