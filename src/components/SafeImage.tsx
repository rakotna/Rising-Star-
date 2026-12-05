import { useState } from 'react';
import { IMAGE_ASSETS } from '../data/assets';
import type { ImageKey } from '../types';

interface SafeImageProps {
  imageKey: ImageKey;
  alt: string;
  className?: string;
}

export function SafeImage({ imageKey, alt, className = '' }: SafeImageProps) {
  const asset = IMAGE_ASSETS[imageKey];
  const [src, setSrc] = useState<string>(asset.hotlink);
  const [failed, setFailed] = useState(false);

  const handleError = () => {
    if (src === asset.hotlink) {
      setSrc(asset.fallback);
    } else {
      setFailed(true);
    }
  };

  if (failed) {
    return (
      <div
        role="img"
        aria-label={alt}
        className={`bg-gradient-to-br from-light-primary-container to-light-secondary-container dark:from-dark-primary-container dark:to-dark-secondary-container flex flex-col items-center justify-center p-4 text-center ${className}`}
      >
        <span className="material-symbols-outlined text-4xl text-light-primary dark:text-dark-primary mb-2" aria-hidden="true">
          sign_language
        </span>
        <span className="font-label text-label-sm text-light-on-primary-container dark:text-dark-on-primary-container">
          {alt}
        </span>
      </div>
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      referrerPolicy="no-referrer"
      onError={handleError}
      className={className}
    />
  );
}
