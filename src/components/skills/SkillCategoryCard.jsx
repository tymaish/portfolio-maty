import { Card } from '@/components/ui/Card';
import { ProgressBar } from '@/components/ui/ProgressBar';

export function SkillCategoryCard({ title, skills }) {
  return (
    <Card className="h-full">
      <h3 className="font-semibold text-ink dark:text-ink-dark">{title}</h3>
      <div className="mt-5 space-y-4">
        {skills.map((skill) => (
          <ProgressBar key={skill.name} label={skill.name} level={skill.level} />
        ))}
      </div>
    </Card>
  );
}
