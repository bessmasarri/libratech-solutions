'use client'

import { Book, Library, Users, Search, Bell, ShieldCheck, ChevronLeft, Smartphone, Monitor, CheckCircle2, Info, Copy } from 'lucide-react'
import Link from 'next/link'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card'
import { useState, useEffect } from 'react'
import { useAuth } from '@/context/auth-context'
import { supabase } from '@/utils/supabase/client'

export default function GuidePage() {
    const { user, loading: authLoading } = useAuth()
    const [role, setRole] = useState<string | null>(null)
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        async function fetchRole() {
            if (!user) {
                setLoading(false)
                return
            }

            let userRole = user.user_metadata?.role
            if (!userRole) {
                const { data: profile } = await supabase
                    .from('profiles')
                    .select('role')
                    .eq('id', user.id)
                    .maybeSingle()
                userRole = profile?.role
            }
            setRole(userRole || 'reader')
            setLoading(false)
        }

        if (!authLoading) {
            fetchRole()
        }
    }, [user, authLoading])

    const isAdmin = role === 'admin' || role === 'supervisor'

    const copyToClipboard = (text: string) => {
        navigator.clipboard.writeText(text)
        alert(`ISBN ${text} copié !`)
    }

    if (authLoading || loading) {
        return (
            <div className="flex items-center justify-center min-h-screen bg-background font-serif">
                <div className="animate-pulse flex items-center gap-2 text-primary">
                    <Book className="w-6 h-6 animate-bounce" />
                    <span>Chargement du grimoire...</span>
                </div>
            </div>
        )
    }

    return (
        <div className="min-h-screen bg-background p-4 md:p-8 font-sans text-foreground">
            {/* Header section with back button */}
            <header className="max-w-6xl mx-auto flex items-center justify-between mb-8 border-b border-border pb-6 animate-in fade-in slide-in-from-top-4 duration-700">
                <div className="flex items-center gap-4">
                    <Button asChild variant="ghost" size="icon" className="hover:bg-primary/10 text-primary">
                        <Link href="/dashboard">
                            <ChevronLeft className="w-6 h-6" />
                        </Link>
                    </Button>
                    <div>
                        <h1 className="text-3xl md:text-5xl font-black font-serif text-primary tracking-tight">Espace d'Aide</h1>
                        <p className="text-muted-foreground italic text-sm md:text-base font-serif mt-1">
                            {isAdmin ? "Guide du Responsable de Bibliothèque" : "Guide de l'Adhérent LibraTech"}
                        </p>
                    </div>
                </div>
                <div className="hidden sm:flex items-center gap-4 bg-primary/5 px-4 py-2 rounded-full border border-primary/10">
                    <span className="text-xs font-bold uppercase tracking-widest text-primary/70">{role}</span>
                    <ShieldCheck className="w-4 h-4 text-primary" />
                </div>
            </header>

            <main className="max-w-6xl mx-auto space-y-12">

                {!isAdmin ? (
                    <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3 animate-in fade-in slide-in-from-bottom-8 duration-700">
                        <Card className="border-none shadow-xl bg-gradient-to-br from-white to-stone-50 overflow-hidden group border border-border/50">
                            <CardHeader className="bg-primary/5 pb-2">
                                <Search className="w-8 h-8 text-primary mb-2 group-hover:scale-110 transition-transform" />
                                <CardTitle className="font-serif">Exploration</CardTitle>
                                <CardDescription>Trouver votre prochaine lecture</CardDescription>
                            </CardHeader>
                            <CardContent className="pt-6 space-y-4 text-sm leading-relaxed">
                                <p>Utilisez la barre de recherche pour filtrer par **Titre**, **Auteur** ou même le code **ISBN** du livre.</p>
                                <div className="p-3 bg-muted/50 rounded-lg border border-border italic">
                                    Astuce : Cochez "En rayon uniquement" pour voir ce qui est prêtable immédiatement.
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="border-none shadow-xl bg-gradient-to-br from-white to-stone-50 overflow-hidden group border border-border/50">
                            <CardHeader className="bg-green-500/5 pb-2">
                                <Library className="w-8 h-8 text-green-600 mb-2 group-hover:scale-110 transition-transform" />
                                <CardTitle className="font-serif">Emprunts & Réservations</CardTitle>
                                <CardDescription>Gérer vos lectures en cours</CardDescription>
                            </CardHeader>
                            <CardContent className="pt-6 space-y-4 text-sm leading-relaxed">
                                <p>Un livre est **disponible** ? Cliquez sur "Emprunter". Il sera ajouté à votre carte pour 2 semaines.</p>
                                <p>Plus de stock ? Utilisez le bouton "Réserver" pour être mis sur liste d'attente.</p>
                            </CardContent>
                        </Card>

                        <Card className="border-none shadow-xl bg-gradient-to-br from-white to-stone-50 overflow-hidden group md:col-span-2 lg:col-span-1 border border-border/50">
                            <CardHeader className="bg-red-500/5 pb-2">
                                <Bell className="w-8 h-8 text-red-600 mb-2 group-hover:scale-110 transition-transform" />
                                <CardTitle className="font-serif">Notifications</CardTitle>
                                <CardDescription>Restez informé en temps réel</CardDescription>
                            </CardHeader>
                            <CardContent className="pt-6 space-y-4 text-sm leading-relaxed">
                                <p>L'icône de cloche 🔔 s'anime lorsque :</p>
                                <ul className="space-y-2">
                                    <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-green-500" /> Un livre réservé est revenu en rayon.</li>
                                    <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-red-500" /> Une date de retour est dépassée.</li>
                                </ul>
                            </CardContent>
                        </Card>
                    </div>
                ) : (
                    <div className="space-y-12 animate-in fade-in slide-in-from-bottom-8 duration-700">
                        <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-2 mt-8">
                            <Card className="border-none shadow-xl bg-card group border border-border">
                                <CardHeader className="bg-muted/50">
                                    <ShieldCheck className="w-10 h-10 text-primary mb-2 group-hover:rotate-12 transition-transform" />
                                    <CardTitle className="font-serif text-2xl">Administration de l'inventaire</CardTitle>
                                    <CardDescription>Gestion des Volumes</CardDescription>
                                </CardHeader>
                                <CardContent className="pt-6 space-y-6">
                                    <div className="space-y-2">
                                        <h4 className="font-bold text-sm text-primary flex items-center gap-2">
                                            Modification Rapide
                                        </h4>
                                        <p className="text-sm text-muted-foreground">Dans le registre, cliquez sur l'icône **Crayon** pour éditer n'importe quel champ (Titre, Auteur, ISBN) directement dans le tableau.</p>
                                    </div>
                                    <div className="space-y-2">
                                        <h4 className="font-bold text-sm text-primary flex items-center gap-2">
                                            Gestion ISBN
                                        </h4>
                                        <p className="text-sm text-muted-foreground">L'ISBN est crucial pour l'indexation. Assurez-vous de le remplir pour chaque nouvel ouvrage.</p>
                                    </div>
                                </CardContent>
                            </Card>

                            <Card className="border-none shadow-xl bg-card group border border-border">
                                <CardHeader className="bg-muted/50">
                                    <Users className="w-10 h-10 text-primary mb-2" />
                                    <CardTitle className="font-serif text-2xl">Membres & Flux</CardTitle>
                                    <CardDescription>Contrôle opérationnel</CardDescription>
                                </CardHeader>
                                <CardContent className="pt-6 space-y-6">
                                    <div className="space-y-2">
                                        <h4 className="font-bold text-sm text-primary">Tableau de Bord</h4>
                                        <p className="text-sm text-muted-foreground">Surveillez les graphiques de distribution. Les retards sont marqués en rouge pour une action immédiate.</p>
                                    </div>
                                    <div className="p-4 bg-primary/5 rounded-xl border border-primary/20">
                                        <p className="text-xs font-serif italic text-primary leading-relaxed">"N'oubliez pas de valider les retours dès réception pour que le système notifie automatiquement les lecteurs en"</p>
                                    </div>
                                </CardContent>
                            </Card>
                        </div>

                        {/* ISBN Examples Section for Admin */}
                        <div className="mt-12">
                            <div className="flex items-center gap-3 mb-6">
                                <div className="h-8 w-1 bg-primary rounded-full"></div>
                                <h3 className="text-2xl font-serif font-bold">Exemples d'ISBN pour vos tests</h3>
                            </div>
                            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                                {[
                                    { isbn: "978-2070413115", title: "Le Petit Prince" },
                                    { isbn: "978-2253006329", title: "L'Alchimiste" },
                                    { isbn: "978-2070360024", title: "L'Étranger" },
                                    { isbn: "978-2266200265", title: "Da Vinci Code" },
                                    { isbn: "978-2070415300", title: "Harry Potter" },
                                    { isbn: "978-2253046233", title: "1984" }
                                ].map((item) => (
                                    <div key={item.isbn} className="flex items-center justify-between p-4 bg-card border border-border rounded-xl hover:border-primary/50 transition-colors group">
                                        <div>
                                            <p className="text-xs font-bold text-primary/70 mb-1">{item.title}</p>
                                            <code className="text-sm font-mono">{item.isbn}</code>
                                        </div>
                                        <Button
                                            variant="ghost"
                                            size="icon"
                                            className="hover:bg-primary/10 text-primary opacity-0 group-hover:opacity-100 transition-opacity"
                                            onClick={() => copyToClipboard(item.isbn)}
                                        >
                                            <Copy className="w-4 h-4" />
                                        </Button>
                                    </div>
                                ))}
                            </div>
                            <div className="mt-4 p-4 bg-blue-50 border border-blue-100 text-blue-800 rounded-xl flex items-start gap-3">
                                <Info className="w-5 h-5 mt-0.5 flex-shrink-0" />
                                <p className="text-sm">Ces codes sont au format standard ISBN-13. Vous pouvez les copier et les utiliser pour mettre à jour les fiches de vos livres.</p>
                            </div>
                        </div>
                    </div>
                )}

                <footer className="text-center py-12 opacity-50 space-y-4">
                    <p className="text-xs font-serif">LibraTech v2.6.0 - Excellence Technique & Conformité ISO 29110</p>
                    <div className="flex justify-center gap-4">
                        <div className="w-2 h-2 rounded-full bg-primary/20"></div>
                        <div className="w-2 h-2 rounded-full bg-primary/40"></div>
                        <div className="w-2 h-2 rounded-full bg-primary/20"></div>
                    </div>
                </footer>
            </main>
        </div>
    )
}
