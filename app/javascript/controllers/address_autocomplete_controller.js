import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="address-autocomplete"
export default class extends Controller {
  static targets = ["input", "suggestions"];

  connect() {

    // This is a code smell since I am exposiing the API Key in the markup.
    this.apiKey = document.querySelector('meta[name="geoapify-key"]').content;
    this.apiURL = document.querySelector('meta[name="geoapify-autocomplete-url"]').content;
    this.filter = "countrycode:us" // Restrict to only US Addresses.
    this.timeout = null;
  }

  search() {
    clearTimeout(this.timeout);

    this.timeout = setTimeout(() => {
      const query = this.inputTarget.value.trim();

      if (query.length < 3) return; // Minimum 3 characters to search

      fetch(`${this.apiURL}?text=${encodeURIComponent(query)}&apiKey=${this.apiKey}&filter=${this.filter}`)
        .then(resp => resp.json())
        .then(data => {
          console.log("data: ", data.features)
          return this.renderSuggestions(data.features)
        })
        .catch(err => {
          console.error("Autocomplete error:", err);
          this.suggestionsTarget.innerHTML = "<div class='error'>Error fetching suggestions</div>";
        })
    }, 300); // Debounce by 300ms
  }

  renderSuggestions(features) {
    this.suggestionsTarget.innerHTML = "";

    features.forEach(feature => {
      const item = document.createElement("div");
      item.classList.add("suggestion-item");
      item.textContent = feature.properties.formatted;

      item.addEventListener("click", () => {
        // This is the complete address provided from Geoapify. Specific should be abstracted so it's not dependent on specify data model
        this.inputTarget.value = feature.properties.formatted;
        this.suggestionsTarget.innerHTML = "";
      });

      this.suggestionsTarget.appendChild(item);
    });
  }
}
