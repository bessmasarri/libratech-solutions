'use client'

import { useState, useEffect } from 'react'
import { supabase } from '@/utils/supabase/client'
import { Search, User, Mail, Shield, Calendar, Loader2 } from 'lucide-react'
import { Input } from '@/components/ui/input'

interface Profile {
    id: string
    email: string
    full_name: string
    role: string
    created_at: string
}

export function AdminUsersRegistry() {
    const [users, setUsers] = useState<Profile[]>([])
    const [loading, setLoading] = useState(true)
    const [searchQuery, setSearchQuery] = useState('')

    useEffect(() => {
        fetchUsers()
    }, [])

    async function fetchUsers() {
        setLoading(true)
        const { data, error } = await supabase
            .from('profiles')
            .select('*')
            .order('created_at', { ascending: false })
        if (data) setUsers(data)
        setLoading(false)
    }

    const filteredUsers = users.filter(u =>
        u.email.toLowerCase().includes(searchQuery.toLowerCase()) ||
        (u.full_name && u.full_name.toLowerCase().includes(searchQuery.toLowerCase()))
    )

    return (
        <div className="space-y-6">
            <div className="flex justify-between items-center">
                <h2 className="text-3xl font-serif text-primary">Registre des Adhérents</h2>
                <div className="text-sm text-muted-foreground bg-muted px-4 py-2 rounded-lg">
                    Total : <span className="font-bold text-foreground">{users.length} membres</span>
                </div>
            </div>

            <div className="relative">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <Input
                    placeholder="Rechercher par nom ou email..."
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    className="pl-10 pb-2.4"
                />
            </div>

            <div className="grid gap-4">
                {loading ? (
                    <div className="flex justify-center p-12">
                        <Loader2 className="w-8 h-8 animate-spin text-primary/50" />
                    </div>
                ) : filteredUsers.length === 0 ? (
                    <div className="text-center p-12 border border-dashed rounded-xl">
                        <p className="text-muted-foreground italic">Aucun membre trouvé.</p>
                    </div>
                ) : (
                    filteredUsers.map((user) => (
                        <div key={user.id} className="group bg-card border rounded-xl p-6 hover:border-primary/50 transition-all shadow-sm">
                            <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
                                <div className="flex items-center gap-4">
                                    <div className={`w-12 h-12 rounded-full flex items-center justify-center ${user.role === 'admin' ? 'bg-red-100 text-red-600' :
                                        user.role === 'supervisor' ? 'bg-purple-100 text-purple-600' : 'bg-blue-100 text-blue-600'}`}>
                                        <User className="w-6 h-6" />
                                    </div>
                                    <div>
                                        <h3 className="font-bold text-lg text-foreground flex items-center gap-2">
                                            {user.full_name || 'Utilisateur sans nom'}
                                            {user.role !== 'reader' && (
                                                <span className={`text-[10px] px-2 py-0.5 rounded-full uppercase font-black ${user.role === 'admin' ? 'bg-red-600 text-white' : 'bg-purple-600 text-white'}`}>
                                                    {user.role}
                                                </span>
                                            )}
                                        </h3>
                                        <div className="flex items-center gap-2 text-sm text-muted-foreground">
                                            <Mail className="w-3 h-3" />
                                            {user.email}
                                        </div>
                                    </div>
                                </div>

                                <div className="flex items-center gap-8 border-t md:border-t-0 md:border-l border-border pt-4 md:pt-0 md:pl-8">
                                    <div className="flex flex-col">
                                        <span className="text-[10px] uppercase tracking-wider text-muted-foreground font-bold">Inscrit le</span>
                                        <div className="flex items-center gap-1.5 text-sm font-semibold">
                                            <Calendar className="w-3.5 h-3.5 text-primary" />
                                            {new Date(user.created_at).toLocaleDateString()}
                                        </div>
                                    </div>
                                    <div className="flex flex-col">
                                        <span className="text-[10px] uppercase tracking-wider text-muted-foreground font-bold">Statut</span>
                                        <div className="flex items-center gap-1.5 text-sm font-semibold text-green-600">
                                            <Shield className="w-3.5 h-3.5" />
                                            Actif
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    ))
                )}
            </div>
        </div>
    )
}
