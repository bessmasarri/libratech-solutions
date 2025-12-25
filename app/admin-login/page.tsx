'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { supabase } from '@/utils/supabase/client'
import { ShieldAlert, Library, Loader2, ArrowLeft } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import Link from 'next/link'

export default function AdminLoginPage() {
    const [loading, setLoading] = useState(false)
    const [error, setError] = useState<string | null>(null)

    // Form states
    const [email, setEmail] = useState('')
    const [password, setPassword] = useState('')

    const router = useRouter()

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)
        setError(null)

        try {
            // 1. Authentification Supabase
            const { data, error: authError } = await supabase.auth.signInWithPassword({
                email,
                password,
            })
            if (authError) throw authError

            const user = data.user
            if (!user) throw new Error("Erreur lors de la récupération de l'utilisateur.")

            // 2. Vérification du Rôle (Avec repli sur l'email si l'ID ne matche pas)
            let { data: profile, error: profileError } = await supabase
                .from('profiles')
                .select('role')
                .eq('id', user.id)
                .maybeSingle()

            if (!profile) {
                console.warn("Profil by ID not found, trying email fallback...")
                const { data: profileByEmail, error: emailError } = await supabase
                    .from('profiles')
                    .select('role')
                    .eq('email', user.email)
                    .maybeSingle()

                if (profileByEmail) {
                    profile = profileByEmail
                } else {
                    console.error("Profil non trouvé. ID Error:", profileError, "Email Error:", emailError)
                    const errorDetail = profileError?.message || emailError?.message || "Inconnu"
                    throw new Error(`Accès interrompu : Votre profil est introuvable (${errorDetail}). Veuillez lancer le script MASTER_SEED_V10_FINAL dans Supabase et vous RE-CONNECTER.`)
                }
            }

            if (profile.role !== 'admin' && profile.role !== 'supervisor') {
                // Si l'utilisateur n'est pas admin, on le déconnecte par sécurité
                await supabase.auth.signOut()
                throw new Error("Accès refusé. Ce compte n'a pas les privilèges Responsable.")
            }

            // 3. Redirection si tout est OK
            router.push('/dashboard')
        } catch (err: any) {
            console.error("Admin Login Error:", err)
            if (err.message.includes("Invalid login credentials")) {
                setError("Email ou mot de passe incorrect.")
            } else {
                setError(err.message)
            }
        } finally {
            setLoading(false)
        }
    }

    return (
        <div className="flex items-center justify-center min-h-screen bg-[#1a0f0a] overflow-hidden relative">
            {/* Brown/Red theme background decoration */}
            <div className="absolute inset-0 z-0">
                <div className="absolute top-0 right-0 w-[500px] h-[500px] bg-red-900/10 rounded-full blur-3xl"></div>
                <div className="absolute bottom-0 left-0 w-[500px] h-[500px] bg-orange-900/10 rounded-full blur-3xl"></div>
            </div>

            <div className="absolute top-8 left-8 z-20">
                <Button variant="ghost" asChild className="text-stone-400 hover:text-white hover:bg-white/10">
                    <Link href="/login" className="flex items-center gap-2">
                        <ArrowLeft className="w-4 h-4" />
                        Retour au site
                    </Link>
                </Button>
            </div>

            <Card className="w-full max-w-md z-10 border-stone-800 bg-stone-900/80 backdrop-blur-md shadow-2xl relative overflow-hidden text-white">
                <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-red-600 via-rose-500 to-red-600"></div>
                <CardHeader className="space-y-4 text-center pb-8 pt-8">
                    <div className="mx-auto w-16 h-16 bg-stone-800 rounded-full flex items-center justify-center border-2 border-red-500/50 mb-2 shadow-inner">
                        <ShieldAlert className="w-8 h-8 text-red-500" />
                    </div>
                    <div className="space-y-2">
                        <CardTitle className="text-3xl font-serif text-red-500 tracking-tight">
                            Portail Administratif
                        </CardTitle>
                        <CardDescription className="text-stone-400 font-serif italic text-base">
                            Accès réservé aux responsables et superviseurs
                        </CardDescription>
                    </div>
                </CardHeader>
                <CardContent>
                    <form onSubmit={handleSubmit} className="space-y-5">
                        <div className="space-y-2">
                            <Label htmlFor="email" className="text-red-500/80 font-serif">Email Professionnel</Label>
                            <Input
                                id="email"
                                type="email"
                                placeholder="votre-email@exemple.com"
                                value={email}
                                onChange={(e) => setEmail(e.target.value)}
                                required
                                className="bg-stone-950/50 border-stone-700 focus:border-red-500 text-white font-sans"
                            />
                        </div>
                        <div className="space-y-2">
                            <Label htmlFor="password" className="text-red-500/80 font-serif">Mot de passe</Label>
                            <Input
                                id="password"
                                type="password"
                                value={password}
                                onChange={(e) => setPassword(e.target.value)}
                                required
                                className="bg-stone-950/50 border-stone-700 focus:border-red-500 text-white font-sans"
                            />
                        </div>

                        {error && (
                            <div className="p-3 bg-red-900/30 text-red-400 text-sm rounded-md border border-red-500/30">
                                {error}
                            </div>
                        )}

                        <Button type="submit" disabled={loading} className="w-full h-11 text-base bg-red-700 hover:bg-red-600 text-white border-none shadow-lg shadow-red-900/20 transition-all font-serif tracking-wide">
                            {loading ? (
                                <>
                                    <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                                    Authentification...
                                </>
                            ) : (
                                'Accéder au Registre'
                            )}
                        </Button>
                    </form>

                    <div className="mt-8 pt-6 border-t border-stone-800 text-center">
                        <p className="text-xs text-stone-500 uppercase tracking-widest font-semibold flex items-center justify-center gap-2">
                            <Library className="w-3 h-3" />
                            LibraTech Solutions System
                        </p>
                    </div>
                </CardContent>
            </Card>
        </div>
    )
}
