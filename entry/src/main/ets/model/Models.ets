export * from './CoreLogic';

export function getAvatarResource(id?: string): Resource {
  switch (id) {
    case 'dog': return $r('app.media.avatar_dog');
    case 'bear': return $r('app.media.avatar_bear');
    case 'pig': return $r('app.media.avatar_pig');
    case 'tiger': return $r('app.media.avatar_tiger');
    case 'bunny': return $r('app.media.avatar_bunny');
    default: return $r('app.media.avatar_cat');
  }
}

export function getIconResource(key: string): Resource {
  switch (key) {
    case 'coat': return $r('app.media.ic_coat');
    case 'shirt': return $r('app.media.ic_shirt');
    case 'pants': return $r('app.media.ic_pants');
    case 'shoe': return $r('app.media.ic_shoe');
    case 'bag': return $r('app.media.ic_bag');
    case 'hat': return $r('app.media.ic_hat');
    case 'glasses': return $r('app.media.ic_glasses');
    case 'gem': return $r('app.media.ic_gem');
    case 'umbrella': return $r('app.media.ic_umbrella');
    case 'luggage': return $r('app.media.ic_luggage');
    case 'phone': return $r('app.media.ic_phone');
    case 'laptop': return $r('app.media.ic_laptop');
    case 'tablet': return $r('app.media.ic_tablet');
    case 'watch': return $r('app.media.ic_watch');
    case 'headphones': return $r('app.media.ic_headphones');
    case 'cam': return $r('app.media.ic_cam');
    case 'keyboard': return $r('app.media.ic_keyboard');
    case 'mouse': return $r('app.media.ic_mouse');
    case 'monitor': return $r('app.media.ic_monitor');
    case 'server': return $r('app.media.ic_server');
    case 'router': return $r('app.media.ic_router');
    case 'speaker': return $r('app.media.ic_speaker');
    case 'lamp': return $r('app.media.ic_lamp');
    case 'armchair': return $r('app.media.ic_armchair');
    case 'bed': return $r('app.media.ic_bed');
    case 'fan': return $r('app.media.ic_fan');
    case 'washer': return $r('app.media.ic_washer');
    case 'fridge': return $r('app.media.ic_fridge');
    case 'robot': return $r('app.media.ic_robot');
    case 'coffee': return $r('app.media.ic_coffee');
    case 'utensils': return $r('app.media.ic_utensils');
    case 'car': return $r('app.media.ic_car');
    case 'ev': return $r('app.media.ic_ev');
    case 'fuel': return $r('app.media.ic_fuel');
    case 'scooter': return $r('app.media.ic_scooter');
    case 'bike': return $r('app.media.ic_bike');
    case 'key': return $r('app.media.ic_key');
    case 'parking': return $r('app.media.ic_parking');
    case 'tent': return $r('app.media.ic_tent');
    case 'shield': return $r('app.media.ic_shield');
    case 'heart': return $r('app.media.ic_heart');
    case 'home': return $r('app.media.ic_home');
    case 'card': return $r('app.media.ic_card');
    case 'doc': return $r('app.media.ic_doc');
    case 'cloud': return $r('app.media.ic_cloud');
    case 'tv': return $r('app.media.ic_tv');
    case 'spark': return $r('app.media.ic_spark');
    case 'music': return $r('app.media.ic_music');
    case 'globe': return $r('app.media.ic_globe');
    case 'milk': return $r('app.media.ic_milk');
    case 'bottle': return $r('app.media.ic_bottle');
    case 'leaf': return $r('app.media.ic_leaf');
    case 'pill': return $r('app.media.ic_pill');
    case 'apple': return $r('app.media.ic_apple');
    case 'bread': return $r('app.media.ic_bread');
    case 'filter': return $r('app.media.ic_filter');
    case 'paw': return $r('app.media.ic_paw');
    case 'book': return $r('app.media.ic_book');
    case 'gamepad': return $r('app.media.ic_gamepad');
    case 'dumbbell': return $r('app.media.ic_dumbbell');
    case 'guitar': return $r('app.media.ic_guitar');
    default: return $r('app.media.ic_box');
  }
}
