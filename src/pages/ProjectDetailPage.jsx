import { Navigate, useParams } from 'react-router-dom';
import { Helmet } from 'react-helmet-async';
import { ProjectDetailLayout } from '@/components/projects/ProjectDetailLayout';
import { projects } from '@/content/projects.content';
import { buildPageTitle } from '@/lib/seo';

export function ProjectDetailPage() {
  const { slug } = useParams();
  const project = projects.find((p) => p.slug === slug);

  if (!project) {
    return <Navigate to="/404" replace />;
  }

  return (
    <>
      <Helmet>
        <title>{buildPageTitle(project.title)}</title>
        <meta name="description" content={project.summary} />
      </Helmet>
      <ProjectDetailLayout project={project} />
    </>
  );
}
