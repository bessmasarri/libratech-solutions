'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { supabase } from '@/utils/supabase/client'
import { Book, Library, Info, Loader2 } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'

export default function LoginPage() {
    const [authMode, setAuthMode] = useState<'login' | 'signup'>('login')
    const [loading, setLoading] = useState(false)
    const [error, setError] = useState<string | null>(null)
    const [message, setMessage] = useState<string | null>(null)

    // Form states
    const [email, setEmail] = useState('')
    const [password, setPassword] = useState('')
    const [name, setName] = useState('')

    const router = useRouter()

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)
        setError(null)

        try {
            if (authMode === 'login') {
                const { data, error } = await supabase.auth.signInWithPassword({
                    email,
                    password,
                })
                if (error) throw error
                router.push('/dashboard')
            } else {
                // SignUp logic
                const { error } = await supabase.auth.signUp({
                    email,
                    password,
                    options: {
                        data: {
                            full_name: name,
                            role: 'reader' // Only readers can sign up
                        }
                    }
                })
                if (error) throw error
                router.push('/dashboard')
            }
        } catch (err: any) {
            setError(err.message)
            // Translate common errors
            if (err.message.includes("Invalid login credentials")) {
                setError("Email ou mot de passe incorrect.")
            } else if (err.message.includes("User already registered")) {
                setError("Un compte avec cet email existe déjà. Veuillez vous connecter.")
            } else {
                setError(err.message)
            }
        } finally {
            setLoading(false)
        }
    }

    return (
        <div className="flex items-center justify-center min-h-screen bg-background overflow-hidden relative">
            {/* Background decoration */}
            <div className="absolute inset-0 z-0">
                <div className="absolute -top-20 -left-20 w-96 h-96 bg-primary/5 rounded-full blur-3xl"></div>
                <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[800px] h-[800px] border border-primary/5 rounded-full opacity-20"></div>
                <div className="absolute bottom-0 right-0 w-[500px] h-[500px] bg-primary/10 rounded-full blur-3xl"></div>
            </div>

            <Card className="w-full max-w-md z-10 border-border bg-card/80 backdrop-blur-md shadow-2xl relative overflow-hidden">
                <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-primary via-primary-light to-primary"></div>
                <CardHeader className="space-y-4 text-center pb-8 pt-8">
                    <div className="mx-auto w-16 h-16 bg-muted rounded-full flex items-center justify-center border-2 border-border mb-2 shadow-inner">
                        <Library className="w-8 h-8 text-primary" />
                    </div>
                    <div className="space-y-2">
                        <CardTitle className="text-3xl font-serif text-primary tracking-tight">
                            {authMode === 'login' ? 'Bienvenue' : 'Créer un compte'}
                        </CardTitle>
                        <CardDescription className="text-muted-foreground font-serif italic text-base">
                            {authMode === 'login'
                                ? 'Connectez-vous à votre espace personnel'
                                : 'Rejoignez notre communauté de lecteurs'}
                        </CardDescription>
                    </div>
                </CardHeader>
                <CardContent>
                    <form onSubmit={handleSubmit} className="space-y-5">
                        {authMode === 'signup' && (
                            <div className="space-y-2">
                                <Label htmlFor="name" className="text-primary font-serif">Nom Complet</Label>
                                <Input
                                    id="name"
                                    type="text"
                                    placeholder="Jean Dupont"
                                    value={name}
                                    onChange={(e) => setName(e.target.value)}
                                    required
                                    className="bg-background/50 border-input focus:border-primary font-sans"
                                />
                            </div>
                        )}
                        <div className="space-y-2">
                            <Label htmlFor="email" className="text-primary font-serif">Email</Label>
                            <Input
                                id="email"
                                type="email"
                                placeholder="nom@exemple.com"
                                value={email}
                                onChange={(e) => setEmail(e.target.value)}
                                required
                                className="bg-background/50 border-input focus:border-primary font-sans"
                            />
                        </div>
                        <div className="space-y-2">
                            <div className="flex items-center justify-between">
                                <Label htmlFor="password" className="text-primary font-serif">Mot de passe</Label>
                                {authMode === 'login' && (
                                    <a href="#" className="text-xs text-primary underline-offset-4 hover:underline font-serif italic">
                                        Mot de passe oublié ?
                                    </a>
                                )}
                            </div>
                            <Input
                                id="password"
                                type="password"
                                value={password}
                                onChange={(e) => setPassword(e.target.value)}
                                required
                                className="bg-background/50 border-input focus:border-primary font-sans"
                            />
                        </div>

                        {error && (
                            <div className="p-3 bg-red-50 text-red-600 text-sm rounded-md border border-red-200">
                                {error}
                            </div>
                        )}

                        {message && (
                            <div className="p-3 bg-green-50 text-green-600 text-sm rounded-md border border-green-200">
                                {message}
                            </div>
                        )}

                        <Button type="submit" disabled={loading} className="w-full h-11 text-base shadow-lg hover:shadow-xl transition-all font-serif tracking-wide">
                            {loading ? (
                                <>
                                    <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                                    Veuillez patienter...
                                </>
                            ) : (
                                authMode === 'login' ? 'Se connecter' : "S'inscrire"
                            )}
                        </Button>
                    </form>


                    <div className="mt-6 text-center text-sm">
                        <span className="text-muted-foreground">
                            {authMode === 'login' ? "Pas encore de compte ? " : "Déjà un compte ? "}
                        </span>
                        <button
                            onClick={() => {
                                setAuthMode(authMode === 'login' ? 'signup' : 'login')
                                setMessage('')
                                setError('')
                            }}
                            className="text-primary font-serif italic hover:underline font-bold"
                        >
                            {authMode === 'login' ? "S'inscrire" : "Se connecter"}
                        </button>
                    </div>
                </CardContent>
            </Card>
        </div>
    )
}
