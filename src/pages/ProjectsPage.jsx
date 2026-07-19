import { useMemo, useState } from 'react';
import { Helmet } from 'react-helmet-async';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { ProjectFilterBar } from '@/components/projects/ProjectFilterBar';
import { ProjectGrid } from '@/components/projects/ProjectGrid';
import { projects, projectCategories } from '@/content/projects.content';
import { buildPageTitle } from '@/lib/seo';

export function ProjectsPage() {
  const [activeCategory, setActiveCategory] = useState('Toutes');
  const [search, setSearch] = useState('');

  const filteredProjects = useMemo(() => {
    const query = search.trim().toLowerCase();
    return projects.filter((project) => {
      const matchesCategory = activeCategory === 'Toutes' || project.category === activeCategory;
      const matchesSearch =
        query.length === 0 ||
        project.title.toLowerCase().includes(query) ||
        project.category.toLowerCase().includes(query) ||
        project.tools.some((tool) => tool.toLowerCase().includes(query));
      return matchesCategory && matchesSearch;
    });
  }, [activeCategory, search]);

  return (
    <>
      <Helmet>
        <title>{buildPageTitle('Projets')}</title>
        <meta
          name="description"
          content="Projets d'analyse de données de Maty Thiaw : ventes, finance, clients, RH et pilotage exécutif."
        />
      </Helmet>

      <div className="py-16">
        <Container>
          <SectionHeading
            level="h1"
            eyebrow="Portfolio"
            title="Tous mes projets"
            description="Filtrez par catégorie ou recherchez un outil pour explorer mes réalisations."
          />

          <div className="mt-8">
            <ProjectFilterBar
              categories={projectCategories}
              activeCategory={activeCategory}
              onCategoryChange={setActiveCategory}
              search={search}
              onSearchChange={setSearch}
            />
          </div>

          <div className="mt-10">
            <ProjectGrid projects={filteredProjects} />
          </div>
        </Container>
      </div>
    </>
  );
}
