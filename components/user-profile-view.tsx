import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"

interface UserProfileViewProps {
    user: any
    role: string | null
    loans: any[]
    reservations: any[]
}

export function UserProfileView({ user, role, loans = [], reservations = [] }: UserProfileViewProps) {

    return (
        <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-700">
            <div className="flex flex-col md:flex-row gap-8">
                {/* Library Card Section */}
                <div className="w-full md:w-1/3">
                    <Card className="w-full bg-card border-border shadow-lg relative overflow-hidden">
                        <div className="absolute top-0 left-0 w-full h-3 bg-gradient-to-r from-primary to-primary-light"></div>
                        <CardHeader className="text-center border-b border-border pb-6">
                            <div className="w-24 h-24 bg-muted text-primary rounded-full mx-auto flex items-center justify-center font-serif text-4xl font-bold border-4 border-card shadow-inner">
                                {user.email?.charAt(0).toUpperCase()}
                            </div>
                            <CardTitle className="mt-4 font-serif text-2xl text-primary">Carte de Bibliothèque</CardTitle>
                            <CardDescription className="text-primary-light uppercase tracking-[0.2em] text-xs font-bold mt-1">
                                Membre Officiel
                            </CardDescription>
                        </CardHeader>
                        <CardContent className="pt-8 space-y-5 font-serif text-foreground">
                            <div className="flex justify-between border-b border-dashed border-border pb-3">
                                <span className="text-muted-foreground">ID Membre</span>
                                <span className="font-mono text-sm">{user.id.slice(0, 8)}...</span>
                            </div>
                            <div className="flex justify-between border-b border-dashed border-border pb-3">
                                <span className="text-muted-foreground">Email</span>
                                <span className="text-sm font-sans">{user.email}</span>
                            </div>
                            <div className="flex justify-between border-b border-dashed border-border pb-3">
                                <span className="text-muted-foreground">Rôle</span>
                                <span className="capitalize font-bold">{role === 'admin' ? 'Responsable' : 'Lecteur'}</span>
                            </div>
                            <div className="flex justify-between items-center pt-2">
                                <span className="text-muted-foreground">Statut</span>
                                <span className="px-3 py-1 bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-100 text-xs uppercase font-bold rounded-full border border-green-200 dark:border-green-800">Actif</span>
                            </div>
                        </CardContent>
                    </Card>
                </div>

                {/* Loans & Reservations */}
                <div className="w-full md:w-2/3 space-y-6">
                    <Card className="group hover:border-primary/50 transition-colors">
                        <CardHeader>
                            <CardTitle className="font-serif text-primary">Emprunts en cours</CardTitle>
                            <CardDescription>Livres que vous empruntez actuellement.</CardDescription>
                        </CardHeader>
                        <CardContent>
                            {loans.length > 0 ? (
                                <div className="space-y-4">
                                    {loans.map(loan => (
                                        <div key={loan.id} className="flex justify-between items-center p-4 border border-border rounded-xl bg-card/50 hover:bg-card hover:shadow-md transition-all">
                                            <div>
                                                <div className="font-serif font-bold text-lg text-foreground">{loan.title}</div>
                                                <div className="text-sm text-muted-foreground italic">{loan.author}</div>
                                            </div>
                                            <div className="text-right">
                                                <div className="text-xs text-muted-foreground uppercase tracking-wider mb-1">Date de retour</div>
                                                <div className="text-sm font-mono font-bold text-red-600 dark:text-red-400">
                                                    {new Date(loan.due_date).toLocaleDateString('fr-FR', {
                                                        day: '2-digit',
                                                        month: '2-digit',
                                                        year: 'numeric'
                                                    })}
                                                </div>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            ) : (
                                <p className="text-muted-foreground italic">Aucun emprunt en cours.</p>
                            )}
                        </CardContent>
                    </Card>

                    <Card className="group hover:border-primary/50 transition-colors">
                        <CardHeader>
                            <CardTitle className="font-serif text-primary">Réservations</CardTitle>
                            <CardDescription>Livres que vous avez demandés.</CardDescription>
                        </CardHeader>
                        <CardContent>
                            {reservations.length > 0 ? (
                                <div className="space-y-4">
                                    {reservations.map(res => (
                                        <div key={res.id} className="flex justify-between items-center p-4 border border-border rounded-xl bg-card/50 hover:bg-card hover:shadow-md transition-all">
                                            <div>
                                                <div className="font-serif font-bold text-lg text-foreground">{res.title}</div>
                                                <div className="text-sm text-muted-foreground italic">{res.author}</div>
                                            </div>
                                            <div className="text-right">
                                                <span className="px-3 py-1 bg-yellow-100 dark:bg-yellow-900 text-yellow-800 dark:text-yellow-100 text-xs font-bold rounded-full border border-yellow-200 dark:border-yellow-800">{res.status}</span>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            ) : (
                                <p className="text-muted-foreground italic">Aucune réservation en cours.</p>
                            )}
                        </CardContent>
                    </Card>
                </div>
            </div>
        </div>
    )
}
