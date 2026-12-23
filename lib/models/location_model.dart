class LocationModel {
  final String id;
  final String name;        // مثال: حديقة الزوراء
  final String area;        // مثال: المنصور / الرصافة
  final String vibe;        // مثال: طبيعة وخضار، تراثي، عصري
  final String description;
  final double lat;         // خط العرض لجلب الطقس الحقيقي من الـ API
  final double lon;         // خط الطول

  const LocationModel({
    required this.id,
    required this.name,
    required this.area,
    required this.vibe,
    required this.description,
    required this.lat,
    required this.lon,
  });
}

// قائمة مواقع التصوير في بغداد
const List<LocationModel> baghdadLocations = [
  LocationModel(
    id: 'zawraa',
    name: 'حديقة الزوراء',
    area: 'المنصور، بغداد',
    vibe: 'طبيعة وخضار',
    description: 'مثالية لجلسات التخرج والبورتريه المفتوح مع مساحات خضراء واسعة.',
    lat: 33.3117,
    lon: 44.3661,
  ),
  LocationModel(
    id: 'mutanabbi',
    name: 'شارع المتنبي والقشلة',
    area: 'الرصافة، بغداد',
    vibe: 'تراثي وكلاسيكي',
    description: 'أجواء بغدادية أصيلة ومميزة لجلسات التصوير الثقافية والـ Reels.',
    lat: 33.3406,
    lon: 44.3886,
  ),
  LocationModel(
    id: 'haifa',
    name: 'شارع حيفا',
    area: 'الكرخ، بغداد',
    vibe: 'حضري وعصري (Urban)',
    description: 'أبنية عالية وزوايا هندسية ممتازة لتصوير الأزياء واللقطات السينمائية.',
    lat: 33.3328,
    lon: 44.3775,
  ),
  LocationModel(
    id: 'abu_nuwas',
    name: 'شارع أبو نؤاس (ضفة دجلة)',
    area: 'الكرادة',
    vibe: 'غروب ورومانسي',
    description: 'إطلالة مفتوحة على نهر دجلة، مثالي لجلسات الغروب والإضاءة الذهبية.',
    lat: 33.3119,
    lon: 44.4150,
  ),
  LocationModel(
    id: 'iraqi_museum',
    name: 'المتحف العراقي',
    area: 'العلاوي',
    vibe: 'تراثي ومعماري',
    description: 'خلفية تاريخية فخمة تجمع بين الحضارة والعمارة البغدادية الأصيلة.',
    lat: 33.3283,
    lon: 44.3842,
  ),
  LocationModel(
    id: 'budoor_baghdad',
    name: 'مدينة بدور بغداد',
    area: 'بغداد',
    vibe: 'عصري ولايف ستايل',
    description: 'أجواء مودرن وإضاءات ليلية مرتبة تناسب تصوير البورتريه والريلز.',
    lat: 33.2778,
    lon: 44.3661,
  ),
];
