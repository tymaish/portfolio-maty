import { Helmet } from 'react-helmet-async';
import { Hero } from '@/sections/Hero';
import { About } from '@/sections/About';
import { ProfessionalProject } from '@/sections/ProfessionalProject';
import { Skills } from '@/sections/Skills';
import { ProjectsPreview } from '@/sections/ProjectsPreview';
import { Certifications } from '@/sections/Certifications';
import { CVSection } from '@/sections/CVSection';
import { FAQ } from '@/sections/FAQ';
import { Contact } from '@/sections/Contact';
import { buildPageTitle } from '@/lib/seo';

export function Home() {
  return (
    <>
      <Helmet>
        <title>{buildPageTitle()}</title>
      </Helmet>
      <Hero />
      <About />
      <ProfessionalProject />
      <Skills />
      <ProjectsPreview />
      <Certifications />
      <CVSection />
      <FAQ />
      <Contact />
    </>
  );
}
