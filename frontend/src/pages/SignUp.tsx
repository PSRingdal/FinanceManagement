import { Link } from "react-router";

export default function SignUp() {

  async function handleSignUp(formData: FormData) {
    const email = formData.get("email")
    const password = formData.get("password")
    const password_confirmation = formData.get("password_confirmation")
    if (typeof email !== "string" || typeof password !== "string" || typeof password_confirmation !== "string") {
      return
    }

  const csrfResponse = await fetch("http://localhost:3000/csrf_token", {
    method: "GET",
    credentials: "include"
  })
    const csrfData = await csrfResponse.json();
    console.log(csrfData)


  const response = await fetch("http://localhost:3000/users", {
    method: "POST",
    headers:  {"Content-Type": "application/json", "X-CSRF-Token": csrfData.csrf_token},
    body: JSON.stringify ({user:{ "email": email, "password": password, "password_confirmation": password_confirmation }}),
    credentials: "include"
  })
    const data = await response.text();
    console.log(response.status)
    console.log(data)
  }

  return(
    <main>
      <form action={handleSignUp}>
        <h1>Create your account</h1>
        <label>
          Email
          <input name="email" type="email" id="email" placeholder="test@mail.com" required />
        </label>
        <label>
          Password
          <input name="password" type="password" id="password" placeholder="*******" required />
        </label>
        <label>
          Confirm password
          <input name="password_confirmation" type="password" id="password_confirmation" placeholder="*******" required/>
        </label>
        <button type="submit">Sign Up</button>
        <Link to="/login">Login</Link>
      </form>
    </main>
  )
}
