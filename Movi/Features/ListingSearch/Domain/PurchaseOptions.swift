// 서버와 주고받을 옵션 ID와 화면에 표시할 한글 이름은 Figma의 옵션 사전을 따릅니다.
enum PurchaseOptions {
    struct Item: Identifiable {
        let id: String
        let name: String
    }
    struct Group {
        let name: String
        let hint: String
        let items: [Item]
    }

    static let groups = [
        Group(name: "편의·공조", hint: "시동, 실내 온도, 트렁크", items: [
            Item(id: "smart_key", name: "스마트키"),
            Item(id: "remote_start", name: "원격 시동"),
            Item(id: "digital_key", name: "디지털 키"),
            Item(id: "power_tailgate", name: "전동 트렁크"),
            Item(id: "heated_wheel", name: "열선 스티어링 휠"),
            Item(id: "dual_climate", name: "독립 온도 조절"),
            Item(id: "air_purifier", name: "공기 청정"),
            Item(id: "auto_wiper", name: "자동 와이퍼")
        ]),
        Group(name: "운전 보조", hint: "차로, 속도, 충돌 방지", items: [
            Item(id: "adaptive_cruise", name: "스마트 크루즈 컨트롤"),
            Item(id: "lane_follow", name: "차로 유지 보조"),
            Item(id: "lane_departure", name: "차로 이탈방지 보조"),
            Item(id: "highway_assist", name: "고속도로 주행 보조"),
            Item(id: "front_collision", name: "전방 충돌방지 보조"),
            Item(id: "blind_collision", name: "후측방 충돌방지 보조"),
            Item(id: "rear_cross", name: "후방 교차 충돌방지 보조"),
            Item(id: "driver_attention", name: "운전자 주의 경고")
        ]),
        Group(name: "주차·시야", hint: "주차 센서, 카메라, 원격 주차", items: [
            Item(id: "rear_camera", name: "후방 카메라"),
            Item(id: "surround_view", name: "서라운드 뷰"),
            Item(id: "blind_monitor", name: "후측방 모니터"),
            Item(id: "front_sensor", name: "전방 주차 센서"),
            Item(id: "rear_sensor", name: "후방 주차 센서"),
            Item(id: "side_sensor", name: "측방 주차 센서"),
            Item(id: "remote_park", name: "원격 주차 보조"),
            Item(id: "parking_collision", name: "주차 충돌방지 보조")
        ]),
        Group(name: "안전", hint: "에어백, 제동, 승객 보호", items: [
            Item(id: "curtain_airbag", name: "커튼 에어백"),
            Item(id: "knee_airbag", name: "무릎 에어백"),
            Item(id: "center_airbag", name: "센터 사이드 에어백"),
            Item(id: "tpms", name: "타이어 공기압 경고"),
            Item(id: "hill_start", name: "경사로 밀림 방지"),
            Item(id: "multi_collision_brake", name: "다중 충돌방지 제동"),
            Item(id: "isofix", name: "유아용 시트 고정 장치"),
            Item(id: "safe_exit", name: "안전 하차 보조")
        ]),
        Group(name: "시트·실내", hint: "열선, 통풍, 전동 시트", items: [
            Item(id: "seat_heat", name: "열선 시트"),
            Item(id: "rear_seat_heat", name: "뒷좌석 열선 시트"),
            Item(id: "vent_front", name: "앞좌석 통풍 시트"),
            Item(id: "vent_rear", name: "뒷좌석 통풍 시트"),
            Item(id: "power_driver", name: "운전석 전동 시트"),
            Item(id: "power_passenger", name: "동승석 전동 시트"),
            Item(id: "seat_memory", name: "운전석 메모리 시트"),
            Item(id: "relaxation", name: "릴랙션 시트")
        ]),
        Group(name: "외관·조명", hint: "램프, 사이드미러, 루프", items: [
            Item(id: "led_light", name: "LED 헤드램프"),
            Item(id: "high_beam", name: "하이빔 보조"),
            Item(id: "day_light", name: "LED 주간주행등"),
            Item(id: "auto_light", name: "오토라이트"),
            Item(id: "fold_mirror", name: "전동 접이식 사이드미러"),
            Item(id: "heated_mirror", name: "열선 사이드미러"),
            Item(id: "sunroof", name: "선루프"),
            Item(id: "roof_rack", name: "루프랙")
        ]),
        Group(name: "인포테인먼트", hint: "내비게이션, 휴대폰, 오디오", items: [
            Item(id: "navigation", name: "내비게이션"),
            Item(id: "bluetooth", name: "블루투스"),
            Item(id: "carplay", name: "애플 카플레이"),
            Item(id: "android_auto", name: "안드로이드 오토"),
            Item(id: "wireless_charge", name: "스마트폰 무선 충전"),
            Item(id: "hud", name: "헤드업 디스플레이"),
            Item(id: "premium_audio", name: "프리미엄 오디오"),
            Item(id: "hipass", name: "하이패스")
        ]),
        Group(name: "전동화·구동", hint: "충전, 회생제동, 사륜구동", items: [
            Item(id: "v2l_inside", name: "실내 V2L"),
            Item(id: "v2l_outside", name: "실외 V2L"),
            Item(id: "battery_heat", name: "배터리 히팅"),
            Item(id: "heat_pump", name: "히트펌프"),
            Item(id: "regen_paddle", name: "회생제동 패들"),
            Item(id: "awd", name: "사륜구동"),
            Item(id: "terrain", name: "터레인 모드"),
            Item(id: "power_charge_door", name: "전동 충전구")
        ])
    ]

    static func names(for ids: Set<String>) -> [String] {
        groups.flatMap(\.items).filter { ids.contains($0.id) }.map(\.name)
    }
}
