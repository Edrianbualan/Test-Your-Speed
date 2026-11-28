import type { MetadataRoute } from 'next';
export default function manifest(): MetadataRoute.Manifest {
  return { name:'Test Your Speed', short_name:'TYS Arena', description:'Practice, improve, and compete in typing tests.', start_url:'/', display:'standalone', background_color:'#0d0f13', theme_color:'#0d0f13', icons:[{src:'/icon.svg',sizes:'any',type:'image/svg+xml',purpose:'any'}] };
}
