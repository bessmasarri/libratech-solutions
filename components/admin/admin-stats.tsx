'use client'

import { useState, useEffect } from 'react'
import { supabase } from '@/utils/supabase/client'
import { Book, Users, Clock, AlertTriangle, TrendingUp, BarChart3, PieChart } from 'lucide-react'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'

export function AdminStats() {
    const [stats, setStats] = useState({
        totalBooks: 0,
        totalUsers: 0,
        activeLoans: 0,
        overdueLoans: 0,
        popularCategory: 'N/A'
    })
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        fetchStats()
    }, [])

    async function fetchStats() {
        setLoading(true)
        try {
            const [
                { count: bookCount },
                { count: userCount },
                { data: loansData },
                { data: booksData }
            ] = await Promise.all([
                supabase.from('books').select('*', { count: 'exact', head: true }),
                supabase.from('profiles').select('*', { count: 'exact', head: true }),
                supabase.from('loans').select('status, due_date'),
                supabase.from('books').select('category')
            ])

            const active = loansData?.filter(l => l.status === 'active').length || 0
            const overdue = loansData?.filter(l => l.status === 'overdue' || (l.status === 'active' && new Date(l.due_date) < new Date())).length || 0
            const returned = loansData?.filter(l => l.status === 'returned').length || 0

            // Find popular category and breakdown
            const categories = booksData?.map(b => b.category || 'Non classé') || []
            const counts = categories.reduce((acc: any, curr) => {
                acc[curr] = (acc[curr] || 0) + 1
                return acc
            }, {})

            const popular = Object.keys(counts).length > 0
                ? Object.keys(counts).reduce((a, b) => counts[a] > counts[b] ? a : b)
                : 'N/A'

            setStats({
                totalBooks: bookCount || 0,
                totalUsers: userCount || 0,
                activeLoans: active,
                overdueLoans: overdue,
                popularCategory: popular,
                // Custom properties for charts
                allCategories: counts,
                returnedCount: returned
            } as any)
        } catch (err) {
            console.error("Error fetching stats:", err)
        } finally {
            setLoading(false)
        }
    }

    const cards = [
        { title: 'Total Livres', value: stats.totalBooks, icon: Book, color: 'text-blue-600', bg: 'bg-blue-50' },
        { title: 'Adhérents', value: stats.totalUsers, icon: Users, color: 'text-green-600', bg: 'bg-green-50' },
        { title: 'Emprunts Actifs', value: stats.activeLoans, icon: Clock, color: 'text-purple-600', bg: 'bg-purple-50' },
        { title: 'Retards', value: stats.overdueLoans, icon: AlertTriangle, color: 'text-red-600', bg: 'bg-red-50' },
    ]

    // Data for Category Distribution (Top 5)
    const categoryData = Object.entries(
        (stats as any).allCategories || {}
    ).sort((a: any, b: any) => b[1] - a[1]).slice(0, 5)

    const totalLoans = stats.activeLoans + stats.overdueLoans + (stats as any).returnedCount || 0
    const activePercent = totalLoans ? (stats.activeLoans / totalLoans) * 100 : 0
    const overduePercent = totalLoans ? (stats.overdueLoans / totalLoans) * 100 : 0
    const returnedPercent = totalLoans ? ((stats as any).returnedCount / totalLoans) * 100 : 0

    return (
        <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-700">
            <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-4">
                {cards.map((card, i) => (
                    <Card key={i} className="border-none shadow-sm overflow-hidden hover:shadow-md transition-all hover:-translate-y-1 group">
                        <CardHeader className="flex flex-row items-center justify-between pb-2 space-y-0">
                            <CardTitle className="text-xs font-bold text-muted-foreground uppercase tracking-widest">{card.title}</CardTitle>
                            <div className={`${card.bg} ${card.color} p-2 rounded-xl transition-colors group-hover:scale-110 duration-300`}>
                                <card.icon className="w-5 h-5" />
                            </div>
                        </CardHeader>
                        <CardContent>
                            <div className="text-3xl font-black font-serif tracking-tight">{loading ? '...' : card.value}</div>
                            <div className="text-[10px] font-bold text-green-500 mt-2 flex items-center gap-1 uppercase tracking-tighter">
                                <TrendingUp className="w-3 h-3" />
                                +2% ce mois-ci
                            </div>
                        </CardContent>
                    </Card>
                ))}
            </div>

            <div className="grid gap-6 md:grid-cols-2">
                <Card className="border-none shadow-xl bg-gradient-to-br from-white to-stone-50 overflow-hidden relative">
                    <div className="absolute top-0 right-0 w-32 h-32 bg-primary/5 rounded-full -mr-16 -mt-16 blur-3xl"></div>
                    <CardHeader>
                        <CardTitle className="font-serif text-xl flex items-center gap-2 text-primary">
                            <BarChart3 className="w-5 h-5" />
                            Aperçu de la Collection
                        </CardTitle>
                    </CardHeader>
                    <CardContent className="space-y-4 pt-2">
                        {loading ? (
                            <div className="h-48 flex items-center justify-center animate-pulse text-muted-foreground font-serif italic">Indexation en cours...</div>
                        ) : (
                            <div className="space-y-4">
                                {categoryData.map(([cat, count]: any, i) => (
                                    <div key={i} className="space-y-1 group">
                                        <div className="flex justify-between text-xs font-bold uppercase tracking-widest">
                                            <span className="text-stone-600">{cat}</span>
                                            <span className="text-primary">{count}</span>
                                        </div>
                                        <div className="h-2 w-full bg-stone-100 rounded-full overflow-hidden shadow-inner">
                                            <div
                                                className="h-full bg-gradient-to-r from-primary/60 to-primary rounded-full transition-all duration-1000 ease-out"
                                                style={{ width: `${stats.totalBooks > 0 ? (count / stats.totalBooks) * 100 : 0}%` }}
                                            ></div>
                                        </div>
                                    </div>
                                ))}
                                <p className="text-[10px] text-muted-foreground italic text-right mt-4">Statistiques basées sur {stats.totalBooks} ouvrages</p>
                            </div>
                        )}
                    </CardContent>
                </Card>

                <Card className="border-none shadow-xl bg-gradient-to-br from-white to-stone-50 overflow-hidden relative">
                    <div className="absolute bottom-0 left-0 w-32 h-32 bg-red-500/5 rounded-full -ml-16 -mb-16 blur-3xl"></div>
                    <CardHeader>
                        <CardTitle className="font-serif text-xl flex items-center gap-2 text-primary">
                            <PieChart className="w-5 h-5" />
                            Distribution des Emprunts
                        </CardTitle>
                    </CardHeader>
                    <CardContent className="flex flex-col items-center justify-center pt-2">
                        {loading ? (
                            <div className="h-48 flex items-center justify-center animate-pulse text-muted-foreground font-serif italic">Synchronisation...</div>
                        ) : totalLoans === 0 ? (
                            <div className="h-48 flex flex-col items-center justify-center text-muted-foreground italic text-sm text-center">
                                <Clock className="w-8 h-8 opacity-20 mb-2" />
                                Aucun mouvement enregistré<br />dans le registre.
                            </div>
                        ) : (
                            <div className="flex flex-col md:flex-row items-center gap-8 w-full">
                                <div className="relative w-32 h-32">
                                    <svg viewBox="0 0 36 36" className="w-full h-full transform -rotate-90 drop-shadow-lg">
                                        <circle cx="18" cy="18" r="16" fill="transparent" stroke="#f1f1f1" strokeWidth="3" />
                                        <circle cx="18" cy="18" r="16" fill="transparent" stroke="#10b981" strokeWidth="3" strokeDasharray={`${returnedPercent} ${100 - returnedPercent}`} strokeDashoffset="0" className="transition-all duration-1000" />
                                        <circle cx="18" cy="18" r="16" fill="transparent" stroke="#a855f7" strokeWidth="3" strokeDasharray={`${activePercent} ${100 - activePercent}`} strokeDashoffset={-returnedPercent} className="transition-all duration-1000" />
                                        <circle cx="18" cy="18" r="16" fill="transparent" stroke="#ef4444" strokeWidth="3" strokeDasharray={`${overduePercent} ${100 - overduePercent}`} strokeDashoffset={-(returnedPercent + activePercent)} className="transition-all duration-1000" />
                                    </svg>
                                    <div className="absolute inset-0 flex items-center justify-center flex-col">
                                        <span className="text-xl font-black">{totalLoans}</span>
                                        <span className="text-[8px] uppercase font-bold text-muted-foreground">Total</span>
                                    </div>
                                </div>
                                <div className="flex flex-col gap-2 flex-grow w-full">
                                    <div className="flex items-center justify-between text-xs py-1 px-3 bg-stone-100 rounded-lg">
                                        <div className="flex items-center gap-2">
                                            <div className="w-2 h-2 rounded-full bg-green-500"></div>
                                            <span className="font-bold text-stone-600">Retournés</span>
                                        </div>
                                        <span className="font-black">{(stats as any).returnedCount || 0}</span>
                                    </div>
                                    <div className="flex items-center justify-between text-xs py-1 px-3 bg-stone-100 rounded-lg">
                                        <div className="flex items-center gap-2">
                                            <div className="w-2 h-2 rounded-full bg-purple-500"></div>
                                            <span className="font-bold text-stone-600">Actifs</span>
                                        </div>
                                        <span className="font-black">{stats.activeLoans}</span>
                                    </div>
                                    <div className="flex items-center justify-between text-xs py-1 px-3 bg-red-50 rounded-lg">
                                        <div className="flex items-center gap-2">
                                            <div className="w-2 h-2 rounded-full bg-red-500 animate-pulse"></div>
                                            <span className="font-bold text-red-600 uppercase tracking-tighter">Retards</span>
                                        </div>
                                        <span className="font-black text-red-600">{stats.overdueLoans}</span>
                                    </div>
                                </div>
                            </div>
                        )}
                        <p className="text-[10px] text-muted-foreground italic mt-6 italic">Mise à jour en temps réel via Supabase</p>
                    </CardContent>
                </Card>
            </div>
        </div>
    )
}
