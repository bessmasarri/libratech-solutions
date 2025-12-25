'use client'

import { Bell, AlertTriangle, CheckCircle, Clock, X } from 'lucide-react'
import { useState, useRef, useEffect } from 'react'
import { Button } from '@/components/ui/button'

interface Notification {
    id: string
    title: string
    message: string
    type: 'overdue' | 'available' | 'info'
    date: Date
}

interface NotificationBadgeProps {
    loans: any[]
    reservations: any[]
    books: any[]
}

export function NotificationBadge({ loans, reservations, books }: NotificationBadgeProps) {
    const [isOpen, setIsOpen] = useState(false)
    const popoverRef = useRef<HTMLDivElement>(null)

    // Close logic when clicking outside
    useEffect(() => {
        function handleClickOutside(event: MouseEvent) {
            if (popoverRef.current && !popoverRef.current.contains(event.target as Node)) {
                setIsOpen(false)
            }
        }
        document.addEventListener("mousedown", handleClickOutside)
        return () => document.removeEventListener("mousedown", handleClickOutside)
    }, [])

    const notifications: Notification[] = []

    // 1. Check for Overdue Loans
    loans.forEach(loan => {
        if (loan.status === 'active' && new Date(loan.due_date) < new Date()) {
            notifications.push({
                id: `overdue-${loan.id}`,
                title: 'Livre en retard !',
                message: `Le livre "${loan.books?.title || 'Volume'}" aurait dû être rendu le ${new Date(loan.due_date).toLocaleDateString()}.`,
                type: 'overdue',
                date: new Date(loan.due_date)
            })
        }
    })

    // 2. Check for Reserved Books that are now available
    reservations.forEach(res => {
        const book = books.find(b => b.id === res.book_id)
        if (book && book.available_quantity > 0) {
            notifications.push({
                id: `available-${res.id}`,
                title: 'Livre disponible !',
                message: `Le livre "${book.title}" que vous avez réservé est de nouveau en rayon.`,
                type: 'available',
                date: new Date()
            })
        }
    })

    const count = notifications.length

    return (
        <div className="relative" ref={popoverRef}>
            <Button
                variant="ghost"
                size="icon"
                className="relative hover:bg-primary/10"
                onClick={() => setIsOpen(!isOpen)}
            >
                <Bell className="w-6 h-6 text-primary" />
                {count > 0 && (
                    <span className="absolute -top-1 -right-1 flex h-5 w-5 items-center justify-center rounded-full bg-red-600 text-[10px] font-bold text-white border-2 border-background animate-bounce">
                        {count}
                    </span>
                )}
            </Button>

            {isOpen && (
                <div className="absolute right-0 mt-2 w-80 bg-card border border-border rounded-xl shadow-2xl z-50 overflow-hidden animate-in fade-in zoom-in-95 duration-200">
                    <div className="bg-primary p-4 text-white flex justify-between items-center">
                        <h3 className="font-serif font-bold flex items-center gap-2 text-sm">
                            <Bell className="w-4 h-4" />
                            Alerte Librarian
                        </h3>
                        <button onClick={() => setIsOpen(false)} className="hover:bg-white/20 p-1 rounded">
                            <X className="w-3 h-3" />
                        </button>
                    </div>
                    <div className="max-h-80 overflow-y-auto divide-y divide-border">
                        {notifications.length === 0 ? (
                            <div className="p-8 text-center text-muted-foreground italic text-sm bg-card">
                                <Clock className="w-8 h-8 mx-auto mb-2 opacity-20" />
                                Aucune notification pour le moment.
                            </div>
                        ) : (
                            notifications.map(notif => (
                                <div key={notif.id} className="p-4 hover:bg-muted/50 transition-colors flex gap-3 bg-card">
                                    <div className="mt-1 flex-shrink-0">
                                        {notif.type === 'overdue' && <AlertTriangle className="w-5 h-5 text-red-500" />}
                                        {notif.type === 'available' && <CheckCircle className="w-5 h-5 text-green-500" />}
                                    </div>
                                    <div className="space-y-1">
                                        <div className="text-sm font-bold text-foreground leading-none">{notif.title}</div>
                                        <p className="text-xs text-muted-foreground leading-snug">{notif.message}</p>
                                        <div className="text-[10px] text-muted-foreground italic">Cliquer pour voir</div>
                                    </div>
                                </div>
                            ))
                        )}
                    </div>
                </div>
            )}
        </div>
    )
}
