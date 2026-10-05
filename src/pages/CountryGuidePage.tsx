import { Helmet } from "react-helmet-async";
import { Link, Navigate, useParams } from "react-router-dom";
import { COUNTRY_GUIDES, findGuide, guidePath } from "@/data/countryGuides";
import { COUNTRY_DATA } from "@/utils/gameSeoConfigs";

const BASE = "https://www.midasbuy.com.pk";

const CountryGuidePage = () => {
  const { countryCode, slug } = useParams();
  const guide = findGuide(countryCode, slug);
  if (!guide) return <Navigate to="/blogs" replace />;

  const cc = guide.country.toLowerCase();
  const url = `${BASE}${guidePath(guide)}`;
  const store = `/midasbuy/${cc}/buy/pubgm`;
  const others = COUNTRY_GUIDES.filter((g) => g.country !== guide.country);

  const articleLd = {
    "@context": "https://schema.org",
    "@type": "Article",
    headline: guide.h1,
    description: guide.metaDescription,
    inLanguage: guide.lang,
    datePublished: guide.published,
    author: { "@type": "Organization", name: "Midasbuy" },
    publisher: { "@type": "Organization", name: "Midasbuy" },
    mainEntityOfPage: url,
  };
  const breadcrumbLd = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: "Midasbuy", item: `${BASE}/` },
      { "@type": "ListItem", position: 2, name: "Blog", item: `${BASE}/blogs` },
      { "@type": "ListItem", position: 3, name: guide.h1, item: url },
    ],
  };

  return (
    <div className="min-h-screen bg-background text-foreground">
      <Helmet htmlAttributes={{ lang: guide.lang, dir: guide.dir }}>
        <title>{guide.metaTitle}</title>
        <meta name="description" content={guide.metaDescription} />
        <meta name="keywords" content={guide.keywords.join(", ")} />
        <meta name="robots" content="index, follow" />
        <link rel="canonical" href={url} />
        <meta property="og:title" content={guide.metaTitle} />
        <meta property="og:description" content={guide.metaDescription} />
        <meta property="og:type" content="article" />
        <meta property="og:url" content={url} />
        <script type="application/ld+json">{JSON.stringify(articleLd)}</script>
        <script type="application/ld+json">{JSON.stringify(breadcrumbLd)}</script>
      </Helmet>

      <article dir={guide.dir} className="mx-auto max-w-3xl px-4 py-10">
        <nav className="mb-6 text-sm text-muted-foreground">
          <Link to="/" className="hover:underline">Midasbuy</Link> / <Link to="/blogs" className="hover:underline">Blog</Link>
        </nav>
        <h1 className="mb-4 text-3xl font-bold leading-tight md:text-4xl">{guide.h1}</h1>
        <p className="mb-8 text-sm text-muted-foreground">
          {COUNTRY_DATA[guide.country]?.name} · <time dateTime={guide.published}>{guide.published}</time>
        </p>

        {guide.intro.map((p, i) => (
          <p key={i} className="mb-4 text-lg leading-relaxed">{p}</p>
        ))}

        <Link to={store} className="my-6 inline-block rounded-lg bg-primary px-6 py-3 font-semibold text-primary-foreground">
          {guide.ctaText}
        </Link>

        {guide.sections.map((s, i) => (
          <section key={i} className="mt-10">
            <h2 className="mb-4 text-2xl font-bold">{s.h2}</h2>
            {s.paragraphs.map((p, j) => (
              <p key={j} className="mb-4 leading-relaxed">{p}</p>
            ))}
            {s.steps && s.steps.length > 0 && (
              <ol className="mb-4 list-decimal space-y-2 ps-6">
                {s.steps.map((st, k) => <li key={k}>{st}</li>)}
              </ol>
            )}
          </section>
        ))}

        <section className="mt-12">
          <h2 className="mb-4 text-2xl font-bold">FAQ</h2>
          {guide.faqs.map((f, i) => (
            <div key={i} className="mb-5 rounded-lg border border-border bg-card p-4">
              <h3 className="mb-2 font-semibold">{f.q}</h3>
              <p className="leading-relaxed text-muted-foreground">{f.a}</p>
            </div>
          ))}
        </section>

        <Link to={store} className="mt-6 inline-block rounded-lg bg-primary px-6 py-3 font-semibold text-primary-foreground">
          {guide.ctaText}
        </Link>
      </article>

      <aside dir="ltr" className="mx-auto max-w-3xl border-t border-border px-4 py-8">
        <h2 className="mb-3 text-lg font-semibold">PUBG Mobile UC guides</h2>
        <ul className="flex flex-wrap gap-x-4 gap-y-2 text-sm">
          {others.map((g) => (
            <li key={g.country}>
              <Link to={guidePath(g)} className="text-primary hover:underline">{COUNTRY_DATA[g.country]?.name}</Link>
            </li>
          ))}
        </ul>
      </aside>
    </div>
  );
};

export default CountryGuidePage;
