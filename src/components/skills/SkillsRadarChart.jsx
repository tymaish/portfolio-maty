import {
  Chart as ChartJS,
  RadialLinearScale,
  PointElement,
  LineElement,
  Filler,
  Tooltip,
  Legend,
} from 'chart.js';
import { Radar } from 'react-chartjs-2';
import { useDarkMode } from '@/hooks/useDarkMode';
import { skillCategories } from '@/content/skills.content';

ChartJS.register(RadialLinearScale, PointElement, LineElement, Filler, Tooltip, Legend);

const allSkills = skillCategories.flatMap((category) => category.skills);

export function SkillsRadarChart() {
  const [isDark] = useDarkMode();

  const gridColor = isDark ? 'rgba(148, 163, 184, 0.2)' : 'rgba(71, 85, 105, 0.15)';
  const tickColor = isDark ? '#94a3b8' : '#475569';
  const accent = isDark ? '#60a5fa' : '#2563eb';

  const data = {
    labels: allSkills.map((s) => s.name),
    datasets: [
      {
        label: 'Niveau auto-évalué',
        data: allSkills.map((s) => s.level),
        backgroundColor: isDark ? 'rgba(96, 165, 250, 0.25)' : 'rgba(37, 99, 235, 0.15)',
        borderColor: accent,
        borderWidth: 2,
        pointBackgroundColor: accent,
      },
    ],
  };

  const options = {
    responsive: true,
    maintainAspectRatio: false,
    plugins: {
      legend: { display: false },
      tooltip: {
        callbacks: { label: (context) => ` ${context.formattedValue}/100` },
      },
    },
    scales: {
      r: {
        min: 0,
        max: 100,
        ticks: { display: false, stepSize: 25 },
        grid: { color: gridColor },
        angleLines: { color: gridColor },
        pointLabels: { color: tickColor, font: { size: 12 } },
      },
    },
  };

  return (
    <div className="h-80 w-full" role="img" aria-label="Graphique radar des niveaux de compétences auto-évalués">
      <Radar data={data} options={options} />
    </div>
  );
}
