import Link from "next/link";
import { Button } from "@/components/ui/button";
import { ArrowRight, BookOpen } from "lucide-react";

export default function Home() {
  return (
    <div className="relative flex flex-col items-center justify-center min-h-screen bg-background text-foreground overflow-hidden">
      {/* Decorative background elements */}
      <div className="absolute top-0 left-0 w-full h-full bg-[radial-gradient(circle_at_50%_0%,rgba(212,175,55,0.15),transparent_50%)]"></div>
      <div className="absolute bottom-0 right-0 w-[500px] h-[500px] bg-primary/5 rounded-full blur-3xl -z-10 translate-x-1/2 translate-y-1/2"></div>

      <main className="relative z-10 flex flex-col items-center gap-8 text-center px-4 max-w-4xl animate-in fade-in zoom-in-95 duration-1000">
        <div className="p-4 bg-muted/50 rounded-full mb-4 border border-border shadow-inner">
          <BookOpen className="w-12 h-12 text-primary" />
        </div>

        <h1 className="text-5xl md:text-7xl font-bold font-serif text-primary tracking-tight">
          LibraTech Solutions
        </h1>

        <p className="text-xl md:text-2xl text-muted-foreground font-serif italic max-w-2xl leading-relaxed">
          "Une gestion intelligente et élégante pour votre bibliothèque."
        </p>

        <div className="mt-8">
          <Button asChild size="lg" className="text-lg px-8 py-6 h-auto shadow-xl shadow-primary/20 hover:shadow-2xl hover:scale-105 transition-all duration-300">
            <Link href="/login" className="flex items-center gap-3">
              Commencer
              <ArrowRight className="w-5 h-5" />
            </Link>
          </Button>
        </div>
      </main>

      <footer className="absolute bottom-8 text-sm text-muted-foreground/60 font-serif">
        © 2025 LibraTech Solutions. Tous droits réservés.
      </footer>
    </div>
  );
}
