'use client'

import { useState, useEffect } from 'react'
import { supabase } from '@/utils/supabase/client'
import { Clock, CheckCircle, RefreshCcw, AlertTriangle, User, Book as BookIcon, Loader2, Calendar } from 'lucide-react'
import { Button } from '@/components/ui/button'

interface Loan {
    id: string
    user_id: string
    book_id: string
    loan_date: string
    due_date: string
    status: 'active' | 'returned' | 'overdue'
    renewals_count: number
    profiles: { full_name: string, email: string }
    books: { title: string, author: string }
}

export function AdminLoansManager() {
    const [loans, setLoans] = useState<Loan[]>([])
    const [loading, setLoading] = useState(true)
    const [actionLoading, setActionLoading] = useState<string | null>(null)

    useEffect(() => {
        fetchLoans()
    }, [])

    async function fetchLoans() {
        setLoading(true)
        const { data, error } = await supabase
            .from('loans')
            .select(`
                *,
                profiles (full_name, email),
                books (title, author)
            `)
            .order('due_date', { ascending: true })
        if (data) setLoans(data)
        setLoading(false)
    }

    const handleReturn = async (loanId: string, bookId: string) => {
        setActionLoading(loanId)
        try {
            // 1. Update loan status
            const { error: loanError } = await supabase
                .from('loans')
                .update({
                    status: 'returned',
                    return_date: new Date().toISOString()
                })
                .eq('id', loanId)

            if (loanError) throw loanError

            // 2. Increment book quantity
            const { data: book } = await supabase.from('books').select('available_quantity').eq('id', bookId).single()
            if (book) {
                await supabase.from('books').update({
                    available_quantity: book.available_quantity + 1,
                    status: 'available' // Reset to available if it was borrowed
                }).eq('id', bookId)
            }

            fetchLoans()
        } catch (err) {
            console.error(err)
            alert("Erreur lors du retour.")
        } finally {
            setActionLoading(null)
        }
    }

    const handleRenew = async (loanId: string, currentDueDate: string) => {
        setActionLoading(loanId)
        try {
            const newDueDate = new Date(currentDueDate)
            newDueDate.setDate(newDueDate.getDate() + 7) // Add 7 days

            const { error } = await supabase
                .from('loans')
                .update({
                    due_date: newDueDate.toISOString(),
                    renewals_count: (loans.find(l => l.id === loanId)?.renewals_count || 0) + 1
                })
                .eq('id', loanId)

            if (error) throw error
            fetchLoans()
        } catch (err) {
            console.error(err)
            alert("Erreur lors du renouvellement.")
        } finally {
            setActionLoading(null)
        }
    }

    return (
        <div className="space-y-6">
            <div className="flex justify-between items-center">
                <h2 className="text-3xl font-serif text-primary">Gestion des Emprunts</h2>
                <div className="flex gap-4">
                    <div className="flex items-center gap-2 text-xs font-bold text-orange-600 bg-orange-50 px-3 py-1.5 rounded-full border border-orange-200">
                        <AlertTriangle className="w-3.5 h-3.5" />
                        {loans.filter(l => l.status === 'overdue').length} retards
                    </div>
                    <div className="flex items-center gap-2 text-xs font-bold text-blue-600 bg-blue-50 px-3 py-1.5 rounded-full border border-blue-200">
                        <Clock className="w-3.5 h-3.5" />
                        {loans.filter(l => l.status === 'active').length} en cours
                    </div>
                </div>
            </div>

            <div className="border rounded-xl overflow-hidden bg-white shadow-sm">
                <div className="overflow-x-auto">
                    <table className="w-full text-left border-collapse">
                        <thead className="bg-stone-50 text-stone-500 uppercase text-[10px] font-black tracking-widest">
                            <tr>
                                <th className="px-6 py-4">Adhérent & Livre</th>
                                <th className="px-6 py-4">Dates</th>
                                <th className="px-6 py-4">Statut</th>
                                <th className="px-6 py-4 text-right">Actions</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-stone-100">
                            {loading ? (
                                <tr>
                                    <td colSpan={4} className="px-6 py-12 text-center">
                                        <Loader2 className="w-8 h-8 animate-spin mx-auto text-primary/30" />
                                    </td>
                                </tr>
                            ) : loans.length === 0 ? (
                                <tr>
                                    <td colSpan={4} className="px-6 py-12 text-center text-stone-400 italic">
                                        Aucun emprunt enregistré.
                                    </td>
                                </tr>
                            ) : (
                                loans.map((loan) => {
                                    const isOverdue = new Date(loan.due_date) < new Date() && loan.status === 'active'
                                    return (
                                        <tr key={loan.id} className={`hover:bg-stone-50 transition-colors ${isOverdue ? 'bg-red-50/30' : ''}`}>
                                            <td className="px-6 py-5">
                                                <div className="flex flex-col gap-1">
                                                    <div className="flex items-center gap-2 font-bold text-stone-900">
                                                        <User className="w-3.5 h-3.5 text-stone-400" />
                                                        {loan.profiles?.full_name}
                                                    </div>
                                                    <div className="flex items-center gap-2 text-sm text-stone-600 italic">
                                                        <BookIcon className="w-3.5 h-3.5 text-stone-400" />
                                                        {loan.books?.title}
                                                    </div>
                                                </div>
                                            </td>
                                            <td className="px-6 py-5">
                                                <div className="flex flex-col text-xs gap-1">
                                                    <div className="flex items-center gap-1.5 text-stone-500">
                                                        <span className="w-3 h-3 rounded-full bg-stone-200 block"></span>
                                                        Début: {new Date(loan.loan_date).toLocaleDateString()}
                                                    </div>
                                                    <div className={`flex items-center gap-1.5 font-bold ${isOverdue ? 'text-red-600' : 'text-stone-800'}`}>
                                                        <Calendar className="w-3.5 h-3.5" />
                                                        Fin: {new Date(loan.due_date).toLocaleDateString()}
                                                    </div>
                                                </div>
                                            </td>
                                            <td className="px-6 py-5">
                                                <div className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-[10px] font-black uppercase tracking-tight
                                                    ${loan.status === 'returned' ? 'bg-green-100 text-green-700' :
                                                        isOverdue ? 'bg-red-100 text-red-700 animate-pulse' : 'bg-blue-100 text-blue-700'}`}>
                                                    {loan.status === 'returned' ? 'Rendu' : isOverdue ? 'En retard' : 'En cours'}
                                                </div>
                                            </td>
                                            <td className="px-6 py-5 text-right">
                                                {loan.status === 'active' && (
                                                    <div className="flex justify-end gap-2">
                                                        <Button
                                                            size="sm"
                                                            variant="outline"
                                                            onClick={() => handleRenew(loan.id, loan.due_date)}
                                                            disabled={actionLoading === loan.id}
                                                            className="h-8 text-xs border-indigo-200 text-indigo-700 hover:bg-indigo-50"
                                                        >
                                                            <RefreshCcw className={`w-3 h-3 mr-1.5 ${actionLoading === loan.id ? 'animate-spin' : ''}`} />
                                                            +7 jours
                                                        </Button>
                                                        <Button
                                                            size="sm"
                                                            onClick={() => handleReturn(loan.id, loan.book_id)}
                                                            disabled={actionLoading === loan.id}
                                                            className="h-8 text-xs bg-green-600 hover:bg-green-700 text-white border-none"
                                                        >
                                                            <CheckCircle className="w-3 h-3 mr-1.5" />
                                                            Rendu
                                                        </Button>
                                                    </div>
                                                )}
                                            </td>
                                        </tr>
                                    )
                                })
                            )}
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    )
}
