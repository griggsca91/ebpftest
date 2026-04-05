package main

import (
	"encoding/json"
	"math/rand"
	"net/http"
	"time"
)

// Book represents a book with title, author, and publication year
type Book struct {
	Title  string `json:"title"`
	Author string `json:"author"`
	Year   int    `json:"year"`
}

// books is a hardcoded slice of classic books
var books = []Book{
	{Title: "The Great Gatsby", Author: "F. Scott Fitzgerald", Year: 1925},
	{Title: "To Kill a Mockingbird", Author: "Harper Lee", Year: 1960},
	{Title: "1984", Author: "George Orwell", Year: 1949},
	{Title: "Pride and Prejudice", Author: "Jane Austen", Year: 1813},
	{Title: "The Catcher in the Rye", Author: "J.D. Salinger", Year: 1951},
	{Title: "The Hobbit", Author: "J.R.R. Tolkien", Year: 1937},
	{Title: "Fahrenheit 451", Author: "Ray Bradbury", Year: 1953},
	{Title: "Moby Dick", Author: "Herman Melville", Year: 1851},
	{Title: "War and Peace", Author: "Leo Tolstoy", Year: 1869},
	{Title: "The Odyssey", Author: "Homer", Year: -800},
}

// randomBookHandler handles GET /api/random-book and returns a random book as JSON
func randomBookHandler(w http.ResponseWriter, r *http.Request) {
	// Select a random book
	book := books[rand.Intn(len(books))]

	// Set content type header
	// w.Header().Set("Content-Type", "application/json")

	h := w.Header()
	h["Content-Type"] = []string{
		"application/json",
	}
	// Encode and write the response
	if err := json.NewEncoder(w).Encode(book); err != nil {
		http.Error(w, "Failed to encode response", http.StatusInternalServerError)
		return
	}
}

func main() {
	// Seed the random number generator
	rand.Seed(time.Now().UnixNano())

	// Register the handler
	http.HandleFunc("/api/random-book", randomBookHandler)

	// Start the server
	addr := ":8083"
	println("Server starting on http://localhost" + addr)
	if err := http.ListenAndServe(addr, nil); err != nil {
		println("Server error:", err.Error())
	}
}
