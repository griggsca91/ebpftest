# Random Book API Server - Design Document

**Date:** 2025-04-03  
**Topic:** Simple Go HTTP server with random book endpoint

## Overview

A lightweight Go HTTP server that provides a single endpoint to return a random book in JSON format.

## Architecture

- **Single file implementation:** All code in `main.go`
- **Zero external dependencies:** Uses only Go standard library (`net/http`, `encoding/json`)
- **Server port:** 8080

## Components

### Data Model

```go
type Book struct {
    Title  string `json:"title"`
    Author string `json:"author"`
    Year   int    `json:"year"`
}
```

### Endpoint

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/random-book` | Returns a random book as JSON |

### Book Collection

A hardcoded slice of 10 classic books:
1. The Great Gatsby (F. Scott Fitzgerald, 1925)
2. To Kill a Mockingbird (Harper Lee, 1960)
3. 1984 (George Orwell, 1949)
4. Pride and Prejudice (Jane Austen, 1813)
5. The Catcher in the Rye (J.D. Salinger, 1951)
6. The Hobbit (J.R.R. Tolkien, 1937)
7. Fahrenheit 451 (Ray Bradbury, 1953)
8. Moby Dick (Herman Melville, 1851)
9. War and Peace (Leo Tolstoy, 1869)
10. The Odyssey (Homer, ~800 BC)

## Data Flow

1. Server starts and listens on port 8080
2. Client sends GET request to `/api/random-book`
3. Handler uses `math/rand` to select a random book from the slice
4. Handler encodes the book to JSON
5. Server responds with `200 OK` and `Content-Type: application/json`

## Error Handling

- JSON encoding errors return `500 Internal Server Error`

## Testing

Manual testing via curl:
```bash
curl http://localhost:8080/api/random-book
```

## Success Criteria

- [ ] Server starts successfully on port 8080
- [ ] `GET /api/random-book` returns valid JSON
- [ ] Each request returns a random book from the collection
- [ ] Response includes proper Content-Type header
