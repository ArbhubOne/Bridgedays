/**
 * Login-Stub.
 * Wird durch echten Supabase-Auth-Flow ersetzt sobald
 * Pricing-Modell festgelegt und Magic-Link / SSO konfiguriert ist.
 */
export default function LoginPage() {
  return (
    <main className="min-h-screen flex items-center justify-center bg-[#0a0a0d] text-[#f5f5f7] p-6">
      <div className="max-w-md w-full text-center space-y-6">
        <div className="text-xl font-semibold tracking-tight">
          bridgedays<span className="text-[#d8c89a]">.</span>
        </div>
        <h1 className="text-3xl font-medium tracking-tight">
          Anmelden kommt <em className="font-serif italic text-[#d8c89a]">in Kürze.</em>
        </h1>
        <p className="text-sm text-neutral-400 leading-relaxed">
          Der Auth-Flow wird gerade vorbereitet. Schau dir solange den Mock-Funnel an:
        </p>
        <div className="flex flex-col gap-2 pt-4">
          <a
            href="/landing-mock.html"
            className="inline-block px-5 py-3 rounded border border-neutral-700 hover:border-[#d8c89a] transition text-sm"
          >
            Landingpage ansehen
          </a>
          <a
            href="/dashboard-mock.html"
            className="inline-block px-5 py-3 rounded bg-[#d8c89a] text-[#0a0a0d] hover:bg-[#e8d8b0] transition text-sm font-semibold"
          >
            Dashboard-Mock öffnen
          </a>
        </div>
      </div>
    </main>
  );
}
