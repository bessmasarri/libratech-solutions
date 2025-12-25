import { useState, useEffect } from "react"
import { Input } from "@/components/ui/input"
import { BookCard } from "@/components/book-card"

interface CatalogViewProps {
    books: any[]
    onBorrow: (id: string) => void
    onReserve: (id: string) => void
}

export function CatalogView({ books, onBorrow, onReserve }: CatalogViewProps) {
    const [searchQuery, setSearchQuery] = useState('')
    const [filterAvailability, setFilterAvailability] = useState(false)
    const [filteredBooks, setFilteredBooks] = useState<any[]>(books)

    useEffect(() => {
        if (books.length > 0) {
            const lowerQuery = searchQuery.toLowerCase()
            const filtered = books.filter(book => {
                const matchesSearch = book.title.toLowerCase().includes(lowerQuery) ||
                    book.author.toLowerCase().includes(lowerQuery) ||
                    (book.isbn && book.isbn.includes(lowerQuery))

                const matchesAvailability = filterAvailability ? book.available_quantity > 0 : true

                return matchesSearch && matchesAvailability
            })
            setFilteredBooks(filtered)
        } else {
            setFilteredBooks([])
        }
    }, [searchQuery, filterAvailability, books])

    return (
        <div className="space-y-8">
            <div className="flex flex-col md:flex-row justify-between items-end gap-4">
                <div>
                    <h2 className="text-3xl font-serif text-primary mb-2">Le Catalogue</h2>
                    <p className="text-muted-foreground">Parcourez notre collection de littérature.</p>
                </div>
                <div className="w-full md:w-1/2 flex flex-col sm:flex-row gap-4 items-center">
                    <div className="flex items-center gap-2 px-3 py-2 bg-card/50 border border-border rounded-md">
                        <input
                            type="checkbox"
                            id="availability-filter"
                            checked={filterAvailability}
                            onChange={(e) => setFilterAvailability(e.target.checked)}
                            className="w-4 h-4 accent-primary"
                        />
                        <label htmlFor="availability-filter" className="text-sm font-serif text-primary cursor-pointer select-none">
                            En rayon uniquement
                        </label>
                    </div>
                    <Input
                        placeholder="Rechercher par titre, auteur ou ISBN..."
                        value={searchQuery}
                        onChange={(e) => setSearchQuery(e.target.value)}
                        className="bg-card/50 border-border text-primary placeholder:text-muted-foreground font-serif flex-grow"
                    />
                </div>
            </div>

            {filteredBooks.length === 0 ? (
                <div className="text-center py-20 border border-dashed border-border rounded-xl bg-card/30">
                    <p className="text-muted-foreground text-lg font-serif italic">Aucun volume trouvé correspondant à votre recherche.</p>
                </div>
            ) : (
                <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-4 xl:grid-cols-5">
                    {filteredBooks.map((book) => (
                        <div key={book.id} className="h-full">
                            <BookCard
                                book={book}
                                onBorrow={onBorrow}
                                onReserve={onReserve}
                            />
                        </div>
                    ))}
                </div>
            )}
        </div>
    )
}
