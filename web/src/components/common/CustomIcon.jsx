import React from 'react';

export default function SvgIcon({ src, width = 24, height = 24, className = "", alt = "", ...props }) {
  return (
    <img
      src={src}
      width={width}
      height={height}
      className={className}
      alt={alt}
      {...props}
    />
  );
};