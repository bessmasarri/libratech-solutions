'use client'

import { LogOut, Book, BookOpen, Clock, User, Library, Search, Info, Users, ChevronLeft, HelpCircle } from 'lucide-react'
import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import Link from 'next/link'
import { useAuth } from '@/context/auth-context'
import { supabase } from '@/utils/supabase/client'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { CatalogView } from '@/components/catalog-view'
import { UserProfileView } from '@/components/user-profile-view'

// Admin Components
import { AdminStats } from '@/components/admin/admin-stats'
import { AdminBooksRegistry } from '@/components/admin/admin-books-registry'
import { AdminUsersRegistry } from '@/components/admin/admin-users-registry'
import { AdminLoansManager } from '@/components/admin/admin-loans-manager'
import { NotificationBadge } from '@/components/notification-badge'

export default function DashboardPage() {
    const { user, loading: authLoading, signOut } = useAuth()
    const router = useRouter()
    const [role, setRole] = useState<string | null>(null)
    const [books, setBooks] = useState<any[]>([])
    const [loans, setLoans] = useState<any[]>([])
    const [reservations, setReservations] = useState<any[]>([])
    const [loadingData, setLoadingData] = useState(false)
    const [activeView, setActiveView] = useState<'catalog' | 'profile'>('catalog')
    const [adminView, setAdminView] = useState<'menu' | 'books' | 'users' | 'loans' | 'stats'>('menu')
    const [error, setError] = useState<string | null>(null)

    useEffect(() => {
        if (!authLoading && !user) {
            router.push('/login')
        }
    }, [user, authLoading, router])

    useEffect(() => {
        async function fetchData() {
            if (!user) return
            setLoadingData(true)

            try {
                // Fetch user role
                let userRole = user.user_metadata?.role

                if (!userRole) {
                    // Try ID first
                    const { data: profileById } = await supabase
                        .from('profiles')
                        .select('role')
                        .eq('id', user.id)
                        .maybeSingle()

                    if (profileById) {
                        userRole = profileById.role
                    } else {
                        // Fallback to Email
                        const { data: profileByEmail } = await supabase
                            .from('profiles')
                            .select('role')
                            .eq('email', user.email)
                            .maybeSingle()

                        if (profileByEmail) {
                            userRole = profileByEmail.role
                        }
                    }
                }

                setRole(userRole || 'reader')

                // Fetch books
                const { data: booksData, error: booksError } = await supabase
                    .from('books')
                    .select('*')
                    .order('title')

                if (booksError) {
                    console.error("Schema query failed for books:", booksError.message)
                    setError(`Erreur d'accès à la base de données : ${booksError.message}. Veuillez contacter l'administrateur.`)
                } else if (booksData) {
                    setBooks(booksData.map(b => ({ ...b, available: b.available_quantity > 0 })))
                }

                // Fetch activities
                const [{ data: loansData }, { data: resData }] = await Promise.all([
                    supabase.from('loans').select('*, books(title, author)').eq('user_id', user.id),
                    supabase.from('reservations').select('*, books(title, author)').eq('user_id', user.id)
                ])

                if (loansData) {
                    setLoans(loansData.map(l => ({
                        ...l,
                        title: l.books?.title || 'Livre inconnu',
                        author: l.books?.author || 'Auteur inconnu'
                    })))
                }

                if (resData) {
                    setReservations(resData.map(r => ({
                        ...r,
                        title: r.books?.title || 'Livre inconnu',
                        author: r.books?.author || 'Auteur inconnu'
                    })))
                }
            } catch (err) {
                console.error("Critical error in Dashboard data fetching:", err)
                setRole('reader')
            } finally {
                setLoadingData(false)
            }
        }

        fetchData()
    }, [user])

    const handleBorrow = async (bookId: string) => {
        if (!user) return

        try {
            const { error: rpcError } = await supabase.rpc('borrow_book', {
                p_book_id: bookId
            })

            if (rpcError) throw rpcError

            setBooks(prev => prev.map(b => {
                if (b.id === bookId) {
                    const newQty = b.available_quantity - 1
                    return { ...b, available_quantity: newQty, available: newQty > 0 }
                }
                return b
            }))

            alert("Emprunt réussi ! Volume réservé pour 14 jours.")
        } catch (err: any) {
            console.error("Borrow error:", err)
            alert("Erreur lors de l'emprunt : " + (err.message || "Accès refusé."))
        }
    }

    const handleReserve = async (bookId: string) => {
        if (!user) return

        try {
            const { error: rpcError } = await supabase.rpc('reserve_book', {
                p_book_id: bookId
            })

            if (rpcError) throw rpcError

            alert("Demande de réservation enregistrée dans le registre.")
        } catch (err: any) {
            console.error("Reserve error:", err)
            alert("Erreur lors de la réservation : " + (err.message || "Accès refusé."))
        }
    }

    if (authLoading || (user && loadingData && role === null)) {
        return (
            <div className="flex items-center justify-center min-h-screen bg-background text-primary font-serif">
                <div className="text-xl animate-pulse flex flex-col items-center gap-4">
                    <div className="w-12 h-12 border-4 border-primary border-t-transparent rounded-full animate-spin"></div>
                    <div>Consultation des archives...</div>
                </div>
            </div>
        )
    }

    if (!user) return null

    const isAdmin = role === 'admin' || role === 'supervisor'

    return (
        <div className="min-h-screen bg-background p-8 font-sans text-foreground">
            <header className="flex items-center justify-between mb-8 border-b border-border pb-4">
                <div className="flex items-center gap-4">
                    {isAdmin && adminView !== 'menu' && (
                        <Button
                            variant="ghost"
                            size="icon"
                            onClick={() => setAdminView('menu')}
                            className="mr-2 hover:bg-primary/10 text-primary"
                        >
                            <ChevronLeft className="w-6 h-6" />
                        </Button>
                    )}
                    <div>
                        <h1 className="text-4xl font-bold font-serif text-primary">LibraTech</h1>
                        <p className="text-muted-foreground italic mt-1 font-serif text-sm">
                            {isAdmin ? 'Portail de Gestion' : 'Espace Adhérent'}
                        </p>
                    </div>
                </div>
                <div className="flex items-center gap-6">
                    <Button asChild variant="outline" size="sm" className="hidden border-primary/30 text-primary hover:bg-primary/10 hover:text-primary sm:flex gap-2 rounded-full px-4 shadow-sm group">
                        <Link href="/guide" className="flex items-center gap-2">
                            <HelpCircle className="w-4 h-4 transition-transform group-hover:rotate-12" />
                            <span className="font-serif font-bold text-xs uppercase tracking-wider">Guide d'Aide</span>
                        </Link>
                    </Button>
                    <Button asChild variant="ghost" size="icon" className="sm:hidden hover:bg-primary/10 text-primary">
                        <Link href="/guide">
                            <HelpCircle className="w-6 h-6" />
                        </Link>
                    </Button>
                    {!isAdmin && (
                        <NotificationBadge
                            loans={loans}
                            reservations={reservations}
                            books={books}
                        />
                    )}
                    <div className="text-right hidden sm:block">
                        <div className="font-bold text-foreground">{user.email}</div>
                        <div className="text-xs uppercase tracking-widest text-primary font-semibold">
                            {isAdmin ? 'Responsable' : 'Lecteur'}
                        </div>
                    </div>
                    <Button variant="outline" onClick={signOut} className="border-primary/50 text-primary hover:bg-primary hover:text-white transition-colors">
                        Se déconnecter
                    </Button>
                </div>
            </header>

            {error && (
                <div className="mb-6 p-4 bg-red-50 border border-red-200 text-red-700 rounded-lg flex items-center gap-3">
                    <Info className="w-5 h-5" />
                    <span>{error}</span>
                </div>
            )}

            {isAdmin ? (
                <div className="animate-in fade-in duration-500">
                    {adminView === 'menu' && (
                        <div className="space-y-8">
                            <AdminStats />
                            <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
                                <Card className="hover:border-primary/50 transition-all hover:shadow-lg group">
                                    <CardHeader>
                                        <CardTitle className="font-serif text-primary flex items-center gap-2">
                                            <Book className="w-5 h-5" />
                                            Registre des Livres
                                        </CardTitle>
                                        <CardDescription>Ajouter, modifier ou supprimer des volumes du catalogue.</CardDescription>
                                    </CardHeader>
                                    <CardContent>
                                        <Button onClick={() => setAdminView('books')} className="w-full bg-primary text-white group-hover:bg-primary/90">Gérer l'Inventaire</Button>
                                    </CardContent>
                                </Card>

                                <Card className="hover:border-primary/50 transition-all hover:shadow-lg group">
                                    <CardHeader>
                                        <CardTitle className="font-serif text-primary flex items-center gap-2">
                                            <Users className="w-5 h-5" />
                                            Registre des Adhérents
                                        </CardTitle>
                                        <CardDescription>Gérer les membres et consulter leurs activités.</CardDescription>
                                    </CardHeader>
                                    <CardContent>
                                        <Button onClick={() => setAdminView('users')} className="w-full bg-primary text-white group-hover:bg-primary/90">Gérer les Membres</Button>
                                    </CardContent>
                                </Card>

                                <Card className="hover:border-primary/50 transition-all hover:shadow-lg group">
                                    <CardHeader>
                                        <CardTitle className="font-serif text-primary flex items-center gap-2">
                                            <Clock className="w-5 h-5" />
                                            Gestion des Emprunts
                                        </CardTitle>
                                        <CardDescription>Suivre les retours, prolonger les prêts et voir les retards.</CardDescription>
                                    </CardHeader>
                                    <CardContent>
                                        <Button onClick={() => setAdminView('loans')} className="w-full bg-primary text-white group-hover:bg-primary/90">Gérer les Flux</Button>
                                    </CardContent>
                                </Card>
                            </div>
                        </div>
                    )}

                    {adminView === 'books' && <AdminBooksRegistry />}
                    {adminView === 'users' && <AdminUsersRegistry />}
                    {adminView === 'loans' && <AdminLoansManager />}
                </div>
            ) : (
                <div className="space-y-6">
                    <div className="flex space-x-2 border-b border-border">
                        <button
                            onClick={() => setActiveView('catalog')}
                            className={`px-6 py-3 font-serif font-bold text-lg rounded-t-xl transition-all relative ${activeView === 'catalog' ? 'text-primary bg-card border-x border-t border-border shadow-sm' : 'text-muted-foreground hover:text-primary hover:bg-card/50'}`}
                        >
                            Le Catalogue
                            {activeView === 'catalog' && <div className="absolute -bottom-[1px] left-0 right-0 h-[1px] bg-card"></div>}
                        </button>
                        <button
                            onClick={() => setActiveView('profile')}
                            className={`px-6 py-3 font-serif font-bold text-lg rounded-t-xl transition-all relative ${activeView === 'profile' ? 'text-primary bg-card border-x border-t border-border shadow-sm' : 'text-muted-foreground hover:text-primary hover:bg-card/50'}`}
                        >
                            Ma Carte de Bibliothèque
                            {activeView === 'profile' && <div className="absolute -bottom-[1px] left-0 right-0 h-[1px] bg-card"></div>}
                        </button>
                    </div>

                    <div className="pt-4 animate-in fade-in zoom-in-95 duration-500">
                        {activeView === 'catalog' ? (
                            <CatalogView
                                books={books}
                                onBorrow={handleBorrow}
                                onReserve={handleReserve}
                            />
                        ) : (
                            <UserProfileView
                                user={user}
                                role={role}
                                loans={loans}
                                reservations={reservations}
                            />
                        )}
                    </div>
                </div>
            )}
        </div>
    )
}
