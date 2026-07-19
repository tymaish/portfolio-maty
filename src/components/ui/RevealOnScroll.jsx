import { motion } from 'framer-motion';
import { fadeUp, revealViewport } from '@/lib/motionVariants';

export function RevealOnScroll({ delay = 0, className, children }) {
  return (
    <motion.div
      className={className}
      initial="hidden"
      whileInView="visible"
      viewport={revealViewport}
      variants={fadeUp}
      transition={{ delay }}
    >
      {children}
    </motion.div>
  );
}
