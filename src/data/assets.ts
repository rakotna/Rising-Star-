import type { ImageKey } from '../types';

export interface ImageAssetEntry {
  hotlink: string;
  fallback: string;
}

export const IMAGE_ASSETS: Record<ImageKey, ImageAssetEntry> = {
  onboarding_hands: {
    hotlink:
      'https://lh3.googleusercontent.com/aida/ALJJyrAEGEMWcBNzT-BqCnGkjBZlSKK1YZ-C8K8dtr99ELwue3BcGPmq4U3hm_3cKyivywqdMM3hHPty7zk2dSdFaDq999-0U7ypyWEF02hXrZBM-tkDzYAAaJUAVlRg4RYnYk0L39HB4I3235zO0TLLC0vjMs_Wx0a01VzrHlO7QBWNhaQwr8iqItBxoU9fFg7n61JR35xBqyFdzyXiQCS-luD670WT9jf8GxXJ95VoE3sLGGehiKZ5sX0c1wMT',
    fallback: '/src/assets/images/onboarding_hands_1796460864460.jpg',
  },
  sign_camera_person: {
    hotlink:
      'https://lh3.googleusercontent.com/aida/ALJJyrDSuKCCkQ6Gfz48Gi96mp6kUBVPv4zYOlEoi6SaFN7fqHI0TCBV2Ss_csuk1lj71dRF8ZK5uAQZb-IQe2ebBlsIODISKeXK56OCS-1CFjUl3qZBYeiGKwLEeQyovhu4xjORFU9J8_libCJoy0FaWPwRAwPcaWDuhbQkBi3rIa1wmXwm8a3r1Kdt6ELJ_11wT88fYK9mkcIBG0uTRFz6TjldJBS9cq4-3JUlb337NiMirW3RZGPiYkJSio-DsY4',
    fallback: '/src/assets/images/sign_camera_person_1796460864612.jpg',
  },
  video_call_colleague: {
    hotlink:
      'https://lh3.googleusercontent.com/aida/ALJJyrDxolBAuHhYa-Kv_mWUdNxaX81hm0-wNmXMhkYJ9hN-P91i1PdrRmX4WF98_WcptvMnu1A1IcazEA9u0jk3LIVJVCRzCoGeEZyYswDmy9V4zsleacPg-6AURxJslpDohGD_sy0WxYNaR8eE2_bZWl3W9AAGnB-6stjeT6ZVgqf2GPFqmt6D65N5NKr4qV-oKm7NJHmbvYeepyuempLeIZOErdJKq1cTvrhIofCk6qjfBz2brkOjCc4FlaxVcHo_3w',
    fallback: '/src/assets/images/video_call_colleague_1796460865413.jpg',
  },
  dict_sign_thumb: {
    hotlink:
      'https://lh3.googleusercontent.com/aida/ALJJyrA-qVdArgOnhw9nvwzsvKmMe8TyGmP5GOrA4OERGrhX10_vmH_IZd8AIlY_Dv8Z17rhtW8QI4MnZxeWwcL0vRrAtYO5yWRESL_dJKNXJ28E10wsMKKconjpllivXa2uBE40fx9ewhuL-MQB-cBtGBsqmHuFLIhyZGhfa2QLMzbPTiVp74IDe59ioSWlxAj_9Yi-KAUpMr_5ht72G2FbctZID4d5xGcBJnVskVAMTH0Fyh5_3AwbiYp1LyU',
    fallback: '/src/assets/images/dict_sign_thumb_1796460865938.jpg',
  },
  meeting_speaker: {
    hotlink:
      'https://lh3.googleusercontent.com/aida/ALJJyrClilbs31xDPbRvmVHc0Hqntn5LCrfENpM5roAzP8my2XgdTwwEJ8yWyeC4QBDTDBKISUr3uYFiGvYmBVMurnnGg6WbVknRFQ6ZjrX9PGHxNI3IU-JGsXearmGdIO9Ebcl_aHc0NxBm87d76v1PyMfrFrXfZBPnFhrXikl0cQOHtCYew1oXStsIrBSy-kUTVnVOICq1g4XFwFFBJgFuDqPQkedoUW46zD-HJCyI8FSal4AI5-AJW12TiAs',
    fallback: '/src/assets/images/meeting_speaker_1796460867093.jpg',
  },
};
