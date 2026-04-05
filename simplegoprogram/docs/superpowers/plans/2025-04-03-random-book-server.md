# Random Book API Server - Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a simple Go HTTP server with a `/api/random-book` endpoint that returns a random book in JSON format.

**Architecture:** Single-file server using Go's standard `net/http` library with no external dependencies. Book data is hardcoded in a slice.

**Tech Stack:** Go 1.25.5, standard library only (`net/http`, `encoding/json`, `math/rand`, `time`)

---

## File Structure

| File | Purpose |
|------|---------|
| `main.go` | Complete server implementation including Book struct, book data, handler, and main function |

---

## Task 1: Create the HTTP Server with Random Book Endpoint

**Files:**
- Create: `main.go`

- [ ] **Step 1: Write the complete server implementation**

```go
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
	w.Header().Set("Content-Type", "application/json")
	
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
	addr := ":8080"
	println("Server starting on http://localhost" + addr)
	if err := http.ListenAndServe(addr, nil); err != nil {
		println("Server error:", err.Error())
	}
}
```

- [ ] **Step 2: Verify the Go code compiles**

Run: `go build -o server main.go`

Expected: No output (successful compilation), `server` binary created

- [ ] **Step 3: Start the server in background and test it**

Run:
```bash
./server &
sleep 1
curl -s http://localhost:8080/api/random-book | head -c 200
echo ""
kill %1
```

Expected output (similar to):
```
Server starting on http://localhost:8080
{"title":"The Hobbit","author":"J.R.R. Tolkien","year":1937}
```

Note: The book returned will be random, so it may differ. Just verify it's valid JSON with title, author, and year fields.

- [ ] **Step 4: Run the server again to verify it returns different random books**

Run:
```bash
./server &
sleep 1
curl -s http://localhost:8080/api/random-book
curl -s http://localhost:8080/api/random-book
curl -s http://localhost:8080/api/random-book
kill %1
```

Expected: Three different JSON responses (or at least the possibility of different responses since it's random).

- [ ] **Step 5: Verify error handling by checking Content-Type header**

Run:
```bash
./server &
sleep 1
curl -s -I http://localhost:8080/api/random-book | grep -i "content-type"
kill %1
```

Expected: `Content-Type: application/json`

---

## Plan Self-Review

**Spec coverage check:**
- ✅ Server starts on port 8080 - Task 1 Step 3
- ✅ GET /api/random-book returns valid JSON - Task 1 Step 3
- ✅ Each request returns a random book - Task 1 Step 4
- ✅ Response includes proper Content-Type header - Task 1 Step 5
- ✅ Book struct with title, author, year - Step 1 code
- ✅ 10 hardcoded books - Step 1 code
- ✅ Error handling for JSON encoding - Step 1 code

**Placeholder scan:**
- ✅ No TBD/TODO/fill in details
- ✅ No vague instructions
- ✅ Exact code provided in Step 1
- ✅ Exact commands with expected output in Steps 2-5

**Type consistency:**
- ✅ Book struct fields: Title (string), Author (string), Year (int) - consistent throughout
