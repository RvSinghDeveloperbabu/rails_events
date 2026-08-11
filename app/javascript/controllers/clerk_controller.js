import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  async signOut(event) {
    event.preventDefault()

    await fetch("/sign_out", {
      method: "DELETE",
      headers: { "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content }
    })

    await window.Clerk.load()
    await window.Clerk.signOut()
    window.location.href = "/"
  }
}
