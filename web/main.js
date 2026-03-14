const productGrid = document.getElementById("product-grid");
const searchInput = document.getElementById("search-input");
const cartList = document.getElementById("cart-list");
const totalPrice = document.getElementById("total-price");
const checkoutBtn = document.getElementById("checkout-btn");
const statusText = document.getElementById("status-text");

const products = [
  { id: "hoodie", name: "Velocity Hoodie", price: 72, category: "apparel" },
  { id: "tee", name: "Shift Performance Tee", price: 38, category: "apparel" },
  { id: "bottle", name: "All-Day Bottle", price: 24, category: "gear" },
  { id: "cap", name: "Aero Running Cap", price: 29, category: "gear" }
];

const cart = new Map();

function money(value) {
  return `$${value.toFixed(2)}`;
}

function renderCart() {
  const entries = Array.from(cart.entries());
  cartList.innerHTML = "";
  let total = 0;

  for (const [id, qty] of entries) {
    const product = products.find((p) => p.id === id);
    if (!product) continue;
    const lineTotal = product.price * qty;
    total += lineTotal;

    const li = document.createElement("li");
    li.className = "cart-item";
    li.innerHTML = `<span>${product.name} x ${qty}</span><strong>${money(lineTotal)}</strong>`;
    cartList.appendChild(li);
  }

  if (entries.length === 0) {
    const li = document.createElement("li");
    li.className = "cart-item cart-empty";
    li.textContent = "Your cart is empty.";
    cartList.appendChild(li);
  }

  totalPrice.textContent = `Total: ${money(total)}`;
}

function addToCart(productId) {
  const qty = cart.get(productId) || 0;
  cart.set(productId, qty + 1);
  renderCart();
}

function renderProducts(query = "") {
  const needle = query.trim().toLowerCase();
  const filtered = products.filter((p) =>
    `${p.name} ${p.category}`.toLowerCase().includes(needle)
  );

  statusText.textContent = "loading";
  window.setTimeout(() => {
    productGrid.innerHTML = "";

    for (const product of filtered) {
      const card = document.createElement("article");
      card.className = "product-card";
      card.innerHTML = `
        <p class="product-category">${product.category}</p>
        <h3>${product.name}</h3>
        <p class="product-price">${money(product.price)}</p>
        <button data-add="${product.id}">Add to Cart</button>
      `;
      productGrid.appendChild(card);
    }

    if (filtered.length === 0) {
      const empty = document.createElement("p");
      empty.className = "empty-results";
      empty.textContent = "No products found.";
      productGrid.appendChild(empty);
    }

    statusText.textContent = "ready";
  }, Math.floor(Math.random() * 170) + 50);
}

productGrid?.addEventListener("click", (event) => {
  const target = event.target;
  if (!(target instanceof HTMLElement)) return;
  const addId = target.getAttribute("data-add");
  if (addId) {
    addToCart(addId);
  }
});

searchInput?.addEventListener("input", () => {
  renderProducts(searchInput.value);
});

checkoutBtn?.addEventListener("click", () => {
  if (cart.size === 0) {
    statusText.textContent = "ready";
    return;
  }
  statusText.textContent = "Order placed";
});

renderProducts();
renderCart();
