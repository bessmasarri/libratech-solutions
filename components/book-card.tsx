import { Card, CardContent, CardFooter, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Button } from "@/components/ui/button"

interface Book {
    id: string
    title: string
    author: string
    isbn: string
    cover_url?: string
    available: boolean
    category?: string
    description?: string
}

interface BookCardProps {
    book: Book
    onBorrow?: (id: string) => void
    onReserve?: (id: string) => void
}

export function BookCard({ book, onBorrow, onReserve }: BookCardProps) {
    // Generate a consistent "soft" gradient based on title length (pseudo-random)
    const gradients = [
        "from-[#d7ccc8] to-[#efebe9]",
        "from-[#efebe9] to-[#d7ccc8]",
        "from-[#d7ccc8]/50 to-[#bcaaa4]/20",
        "from-[#fff8e1] to-[#efebe9]"
    ];
    const gradient = gradients[book.title.length % gradients.length];

    return (
        <Card className="flex flex-col h-full border-none shadow-md hover:shadow-xl transition-all duration-500 rounded-[1.5rem] bg-white overflow-hidden group hover:-translate-y-2">

            {/* Cover Area (Image or Typographic) */}
            <div className={`relative w-full aspect-[2/3] overflow-hidden ${book.cover_url ? '' : `bg-gradient-to-br ${gradient} flex items-center justify-center p-6 text-center`}`}>
                {book.cover_url ? (
                    <img
                        src={book.cover_url}
                        alt={book.title}
                        className="h-full w-full object-cover transition-transform duration-700 group-hover:scale-110"
                    />
                ) : (
                    <div className="flex flex-col items-center justify-center h-full space-y-4">
                        <div className="w-16 h-1 bg-primary/20 rounded-full mb-2"></div>
                        <h3 className="font-serif text-2xl font-bold text-primary/80 leading-tight italic">
                            {book.title}
                        </h3>
                        <p className="text-sm font-medium text-muted-foreground uppercase tracking-widest text-[0.65rem]">
                            {book.author}
                        </p>
                    </div>
                )}

                {/* Available Badge - Floating */}
                <div className="absolute top-4 right-4 z-10">
                    <div className={`
                        px-3 py-1 rounded-full text-[0.65rem] font-bold uppercase tracking-widest shadow-sm backdrop-blur-md
                        ${book.available
                            ? 'bg-green-100/90 text-green-800'
                            : 'bg-red-100/90 text-red-800'}
                    `}>
                        {book.available ? 'Disponible' : 'Indisponible'}
                    </div>
                </div>
            </div>

            {/* Info Content */}
            <CardContent className="p-6 flex flex-col items-center text-center flex-grow bg-white relative z-20">
                {/* If cover exists, we show title/author here. If NOT, we already showed it in the big area, so maybe we just show meta here? 
                    Actually, for consistency, let's always show basic info here too, or just description/category.
                    Let's switch: consistent "Title" here is safer.
                */}
                <div className="mb-2 text-[0.65rem] font-bold uppercase tracking-widest text-primary/40">
                    {book.category || 'Général'}
                </div>

                {book.cover_url && (
                    <>
                        <CardTitle className="font-serif text-xl font-bold text-primary mb-1 line-clamp-1">
                            {book.title}
                        </CardTitle>
                        <p className="text-sm text-muted-foreground mb-4 italic">
                            {book.author}
                        </p>
                    </>
                )}

                <p className="text-sm text-muted-foreground/80 line-clamp-3 leading-relaxed">
                    {book.description || "Aucune description disponible."}
                </p>
            </CardContent>

            <CardFooter className="p-6 pt-0 bg-white">
                {book.available ? (
                    <Button
                        className="w-full rounded-full font-bold tracking-wide py-6 shadow-orange-900/10 hover:shadow-orange-900/20 bg-primary text-white hover:bg-primary/90 transition-all duration-300"
                        onClick={() => onBorrow?.(book.id)}
                    >
                        Emprunter
                    </Button>
                ) : (
                    <Button
                        variant="outline"
                        className="w-full rounded-full border-2 border-primary/20 text-primary hover:bg-primary hover:text-white hover:border-primary transition-all duration-300 py-6 font-bold"
                        onClick={() => onReserve?.(book.id)}
                    >
                        Réserver
                    </Button>
                )}
            </CardFooter>
        </Card>
    )
}
