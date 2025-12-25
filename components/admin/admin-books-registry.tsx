'use client'

import { useState, useEffect } from 'react'
import { supabase } from '@/utils/supabase/client'
import { Search, Plus, Edit2, Trash2, X, Check, Save, Loader2, AlertCircle } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'

interface Book {
    id: string
    title: string
    author: string
    category: string
    isbn: string
    quantity: number
    available_quantity: number
    status: 'available' | 'borrowed' | 'reserved' | 'maintenance'
    description: string
}

export function AdminBooksRegistry() {
    const [books, setBooks] = useState<Book[]>([])
    const [loading, setLoading] = useState(true)
    const [searchQuery, setSearchQuery] = useState('')
    const [isEditing, setIsEditing] = useState<string | null>(null)
    const [showAddForm, setShowAddForm] = useState(false)
    const [formLoading, setFormLoading] = useState(false)

    // Form data for adding
    const [formData, setFormData] = useState({
        title: '',
        author: '',
        category: '',
        isbn: '',
        quantity: 1,
        status: 'available' as Book['status'],
        description: ''
    })

    // Form data for editing
    const [editData, setEditData] = useState<Book | null>(null)

    useEffect(() => {
        fetchBooks()
    }, [])

    async function fetchBooks() {
        setLoading(true)
        const { data, error } = await supabase
            .from('books')
            .select('*')
            .order('title')
        if (data) setBooks(data)
        setLoading(false)
    }

    const handleAddBook = async (e: React.FormEvent) => {
        e.preventDefault()
        setFormLoading(true)
        const { error } = await supabase.from('books').insert([
            {
                ...formData,
                available_quantity: formData.quantity
            }
        ])
        if (!error) {
            alert("Livre ajouté avec succès à la bibliothèque !");
            setShowAddForm(false)
            setFormData({ title: '', author: '', category: '', isbn: '', quantity: 1, status: 'available', description: '' })
            fetchBooks()
        } else {
            alert("Erreur lors de l'ajout : " + error.message);
        }
        setFormLoading(false)
    }

    const startEditing = (book: Book) => {
        setIsEditing(book.id)
        setEditData({ ...book })
    }

    const cancelEditing = () => {
        setIsEditing(null)
        setEditData(null)
    }

    const handleUpdate = async () => {
        if (!editData) return
        setFormLoading(true)

        // Find the original book to calculate available_quantity delta
        const originalBook = books.find(b => b.id === editData.id)
        let newAvailable = editData.available_quantity

        if (originalBook && editData.quantity !== originalBook.quantity) {
            const delta = editData.quantity - originalBook.quantity
            newAvailable = Math.max(0, originalBook.available_quantity + delta)
        }

        const { error } = await supabase
            .from('books')
            .update({
                title: editData.title,
                author: editData.author,
                category: editData.category,
                quantity: editData.quantity,
                available_quantity: newAvailable,
                status: editData.status,
                isbn: editData.isbn,
                description: editData.description
            })
            .eq('id', editData.id)

        if (!error) {
            alert("Livre modifié avec succès !");
            setIsEditing(null)
            setEditData(null)
            fetchBooks()
        } else {
            alert("Erreur lors de la modification : " + error.message);
        }
        setFormLoading(false)
    }

    const handleDelete = async (id: string) => {
        if (!confirm('Êtes-vous sûr de vouloir supprimer ce livre ?')) return
        const { error } = await supabase.from('books').delete().eq('id', id)
        if (!error) fetchBooks()
    }

    const filteredBooks = books.filter(b =>
        b.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
        b.author.toLowerCase().includes(searchQuery.toLowerCase()) ||
        (b.isbn && b.isbn.toLowerCase().includes(searchQuery.toLowerCase()))
    )

    return (
        <div className="space-y-6">
            <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
                <h2 className="text-3xl font-serif text-primary">Registre des Livres</h2>
                <Button onClick={() => setShowAddForm(!showAddForm)} className="bg-primary text-white">
                    {showAddForm ? <X className="w-4 h-4 mr-2" /> : <Plus className="w-4 h-4 mr-2" />}
                    {showAddForm ? 'Annuler' : 'Ajouter un Livre'}
                </Button>
            </div>

            {showAddForm && (
                <Card className="border-primary/20 bg-primary/5">
                    <CardHeader>
                        <CardTitle className="text-xl font-serif">Nouveau Volume</CardTitle>
                    </CardHeader>
                    <CardContent>
                        <form onSubmit={handleAddBook} className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                            <div className="space-y-2">
                                <Label>Titre</Label>
                                <Input required value={formData.title} onChange={e => setFormData({ ...formData, title: e.target.value })} />
                            </div>
                            <div className="space-y-2">
                                <Label>Auteur</Label>
                                <Input required value={formData.author} onChange={e => setFormData({ ...formData, author: e.target.value })} />
                            </div>
                            <div className="space-y-2">
                                <Label>Catégorie</Label>
                                <Input required value={formData.category} onChange={e => setFormData({ ...formData, category: e.target.value })} />
                            </div>
                            <div className="space-y-2">
                                <Label>Quantité Totale</Label>
                                <Input type="number" required min="1" value={formData.quantity} onChange={e => setFormData({ ...formData, quantity: parseInt(e.target.value) })} />
                            </div>
                            <div className="space-y-2">
                                <Label>État Initial</Label>
                                <select
                                    className="w-full h-10 px-3 py-2 bg-background border rounded-md text-sm"
                                    value={formData.status}
                                    onChange={e => setFormData({ ...formData, status: e.target.value as any })}
                                >
                                    <option value="available">Disponible</option>
                                    <option value="maintenance">En Maintenance</option>
                                    <option value="reserved">Réservé</option>
                                </select>
                            </div>
                            <div className="space-y-2">
                                <Label>ISBN</Label>
                                <Input value={formData.isbn} onChange={e => setFormData({ ...formData, isbn: e.target.value })} />
                            </div>
                            <div className="md:col-span-2 lg:col-span-2 space-y-2">
                                <Label>Description</Label>
                                <Input value={formData.description} onChange={e => setFormData({ ...formData, description: e.target.value })} />
                            </div>
                            <Button type="submit" disabled={formLoading} className="md:col-span-2 lg:col-span-3 h-11 bg-primary text-white">
                                {formLoading ? <Loader2 className="w-4 h-4 animate-spin" /> : 'Enregistrer dans la bibliothèque'}
                            </Button>
                        </form>
                    </CardContent>
                </Card>
            )}

            <div className="relative">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <Input
                    placeholder="Filtrer par titre ou auteur..."
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    className="pl-10"
                />
            </div>

            {/* Desktop Table View */}
            <div className="hidden md:block border rounded-xl overflow-hidden bg-card shadow-sm">
                <table className="w-full text-left border-collapse">
                    <thead className="bg-muted/50 text-muted-foreground uppercase text-[10px] tracking-widest font-bold">
                        <tr>
                            <th className="px-6 py-4">Livre / Auteur</th>
                            <th className="px-6 py-4">Catégorie</th>
                            <th className="px-6 py-4">État</th>
                            <th className="px-6 py-4">Stock</th>
                            <th className="px-6 py-4 text-right">Actions</th>
                        </tr>
                    </thead>
                    <tbody className="divide-y divide-border">
                        {loading ? (
                            <tr>
                                <td colSpan={5} className="px-6 py-10 text-center">
                                    <Loader2 className="w-8 h-8 animate-spin mx-auto text-primary/50" />
                                </td>
                            </tr>
                        ) : filteredBooks.length === 0 ? (
                            <tr>
                                <td colSpan={5} className="px-6 py-10 text-center text-muted-foreground italic">
                                    Aucun livre trouvé.
                                </td>
                            </tr>
                        ) : (
                            filteredBooks.map((book) => {
                                const editing = isEditing === book.id && editData
                                return (
                                    <tr key={book.id} className={`transition-colors ${editing ? 'bg-primary/5' : 'hover:bg-muted/30'}`}>
                                        <td className="px-6 py-4">
                                            {editing ? (
                                                <div className="space-y-2">
                                                    <Input size={1} className="h-8 font-bold" value={editData.title} onChange={e => setEditData({ ...editData, title: e.target.value })} />
                                                    <Input size={1} className="h-7 text-xs" value={editData.author} onChange={e => setEditData({ ...editData, author: e.target.value })} />
                                                    <Input size={1} className="h-6 text-[10px] font-mono" placeholder="ISBN" value={editData.isbn} onChange={e => setEditData({ ...editData, isbn: e.target.value })} />
                                                </div>
                                            ) : (
                                                <>
                                                    <div className="font-bold text-foreground">{book.title}</div>
                                                    <div className="text-sm text-muted-foreground">{book.author}</div>
                                                    {book.isbn && <div className="text-[10px] text-primary/70 font-mono mt-1">ISBN: {book.isbn}</div>}
                                                </>
                                            )}
                                        </td>
                                        <td className="px-6 py-4 text-sm">
                                            {editing ? (
                                                <Input size={1} className="h-8" value={editData.category} onChange={e => setEditData({ ...editData, category: e.target.value })} />
                                            ) : (
                                                book.category
                                            )}
                                        </td>
                                        <td className="px-6 py-4">
                                            {editing ? (
                                                <select
                                                    className="h-8 px-2 py-1 bg-background border rounded text-xs"
                                                    value={editData.status}
                                                    onChange={e => setEditData({ ...editData, status: e.target.value as any })}
                                                >
                                                    <option value="available">Disponible</option>
                                                    <option value="borrowed">Emprunté</option>
                                                    <option value="reserved">Réservé</option>
                                                    <option value="maintenance">Maintenance</option>
                                                </select>
                                            ) : (
                                                <span className={`px-2 py-1 rounded-full text-[10px] uppercase font-bold ${book.status === 'available' ? 'bg-green-100 text-green-700' :
                                                    book.status === 'maintenance' ? 'bg-orange-100 text-orange-700' :
                                                        'bg-blue-100 text-blue-700'
                                                    }`}>
                                                    {book.status === 'available' ? 'Disponible' :
                                                        book.status === 'maintenance' ? 'Maintenance' :
                                                            book.status}
                                                </span>
                                            )}
                                        </td>
                                        <td className="px-6 py-4 text-sm">
                                            {editing ? (
                                                <div className="flex items-center gap-1 font-mono">
                                                    <span>{book.available_quantity}</span>
                                                    <span>/</span>
                                                    <Input
                                                        type="number"
                                                        className="w-16 h-8 text-center"
                                                        value={editData.quantity}
                                                        onChange={e => setEditData({ ...editData, quantity: parseInt(e.target.value) })}
                                                    />
                                                </div>
                                            ) : (
                                                <span className="font-mono">{book.available_quantity}/{book.quantity}</span>
                                            )}
                                        </td>
                                        <td className="px-6 py-4 text-right">
                                            <div className="flex justify-end gap-2">
                                                {editing ? (
                                                    <>
                                                        <Button variant="ghost" size="icon" onClick={handleUpdate} className="text-green-600 hover:bg-green-50">
                                                            <Check className="w-4 h-4" />
                                                        </Button>
                                                        <Button variant="ghost" size="icon" onClick={cancelEditing} className="text-stone-400 hover:bg-stone-50">
                                                            <X className="w-4 h-4" />
                                                        </Button>
                                                    </>
                                                ) : (
                                                    <>
                                                        <Button variant="ghost" size="icon" onClick={() => startEditing(book)} className="text-primary hover:text-primary hover:bg-primary/10">
                                                            <Edit2 className="w-4 h-4" />
                                                        </Button>
                                                        <Button variant="ghost" size="icon" onClick={() => handleDelete(book.id)} className="text-red-500 hover:text-red-600 hover:bg-red-50">
                                                            <Trash2 className="w-4 h-4" />
                                                        </Button>
                                                    </>
                                                )}
                                            </div>
                                        </td>
                                    </tr>
                                )
                            })
                        )}
                    </tbody>
                </table>
            </div>

            {/* Mobile Card View */}
            <div className="md:hidden space-y-4">
                {loading ? (
                    <div className="flex justify-center py-10">
                        <Loader2 className="w-8 h-8 animate-spin text-primary/50" />
                    </div>
                ) : filteredBooks.length === 0 ? (
                    <div className="text-center py-10 text-muted-foreground italic">
                        Aucun livre trouvé.
                    </div>
                ) : (
                    filteredBooks.map((book) => {
                        const editing = isEditing === book.id && editData
                        return (
                            <Card key={book.id} className={`${editing ? 'border-primary bg-primary/5' : ''}`}>
                                <CardContent className="p-4 space-y-3">
                                    {editing ? (
                                        <>
                                            <div className="space-y-2">
                                                <Label className="text-xs text-muted-foreground">Titre</Label>
                                                <Input className="font-bold" value={editData.title} onChange={e => setEditData({ ...editData, title: e.target.value })} />
                                            </div>
                                            <div className="space-y-2">
                                                <Label className="text-xs text-muted-foreground">Auteur</Label>
                                                <Input value={editData.author} onChange={e => setEditData({ ...editData, author: e.target.value })} />
                                            </div>
                                            <div className="space-y-2">
                                                <Label className="text-xs text-muted-foreground">ISBN</Label>
                                                <Input className="font-mono text-sm" value={editData.isbn} onChange={e => setEditData({ ...editData, isbn: e.target.value })} />
                                            </div>
                                            <div className="space-y-2">
                                                <Label className="text-xs text-muted-foreground">Catégorie</Label>
                                                <Input value={editData.category} onChange={e => setEditData({ ...editData, category: e.target.value })} />
                                            </div>
                                            <div className="space-y-2">
                                                <Label className="text-xs text-muted-foreground">État</Label>
                                                <select
                                                    className="w-full h-10 px-3 py-2 bg-background border rounded-md text-sm"
                                                    value={editData.status}
                                                    onChange={e => setEditData({ ...editData, status: e.target.value as any })}
                                                >
                                                    <option value="available">Disponible</option>
                                                    <option value="borrowed">Emprunté</option>
                                                    <option value="reserved">Réservé</option>
                                                    <option value="maintenance">Maintenance</option>
                                                </select>
                                            </div>
                                            <div className="space-y-2">
                                                <Label className="text-xs text-muted-foreground">Quantité Totale</Label>
                                                <Input
                                                    type="number"
                                                    value={editData.quantity}
                                                    onChange={e => setEditData({ ...editData, quantity: parseInt(e.target.value) })}
                                                />
                                            </div>
                                            <div className="flex gap-2 pt-2">
                                                <Button onClick={handleUpdate} className="flex-1 bg-green-600 hover:bg-green-700 text-white">
                                                    <Check className="w-4 h-4 mr-2" />
                                                    Enregistrer
                                                </Button>
                                                <Button onClick={cancelEditing} variant="outline" className="flex-1">
                                                    <X className="w-4 h-4 mr-2" />
                                                    Annuler
                                                </Button>
                                            </div>
                                        </>
                                    ) : (
                                        <>
                                            <div>
                                                <div className="font-bold text-lg text-foreground">{book.title}</div>
                                                <div className="text-sm text-muted-foreground mt-1">{book.author}</div>
                                                {book.isbn && <div className="text-xs text-primary/70 font-mono mt-1">ISBN: {book.isbn}</div>}
                                            </div>

                                            <div className="grid grid-cols-2 gap-3 pt-2 border-t">
                                                <div>
                                                    <div className="text-xs text-muted-foreground mb-1">Catégorie</div>
                                                    <div className="text-sm font-medium">{book.category}</div>
                                                </div>
                                                <div>
                                                    <div className="text-xs text-muted-foreground mb-1">État</div>
                                                    <span className={`inline-block px-2 py-1 rounded-full text-[10px] uppercase font-bold ${book.status === 'available' ? 'bg-green-100 text-green-700' :
                                                        book.status === 'maintenance' ? 'bg-orange-100 text-orange-700' :
                                                            'bg-blue-100 text-blue-700'
                                                        }`}>
                                                        {book.status === 'available' ? 'Disponible' :
                                                            book.status === 'maintenance' ? 'Maintenance' :
                                                                book.status}
                                                    </span>
                                                </div>
                                                <div>
                                                    <div className="text-xs text-muted-foreground mb-1">Stock</div>
                                                    <div className="text-sm font-mono font-medium">{book.available_quantity}/{book.quantity}</div>
                                                </div>
                                            </div>

                                            <div className="flex gap-2 pt-3 border-t">
                                                <Button onClick={() => startEditing(book)} className="flex-1 bg-primary text-white">
                                                    <Edit2 className="w-4 h-4 mr-2" />
                                                    Modifier
                                                </Button>
                                                <Button onClick={() => handleDelete(book.id)} variant="outline" className="flex-1 text-red-600 border-red-200 hover:bg-red-50">
                                                    <Trash2 className="w-4 h-4 mr-2" />
                                                    Supprimer
                                                </Button>
                                            </div>
                                        </>
                                    )}
                                </CardContent>
                            </Card>
                        )
                    })
                )}
            </div>
        </div>
    )
}
