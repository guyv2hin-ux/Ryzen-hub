# Checklist: script kiểu Banana (Blox Fruits) đầy đủ chức năng

Giả định: "Banana" = Banana Hub cho Blox Fruits. Danh sách này là checklist chung theo các script hub cùng loại, không phải bản sao danh sách tính năng chính xác của Banana ở bản hiện tại. Cần mở Banana ra đối chiếu từng mục.

Quy ước trạng thái: [ ] chưa làm, [x] xong, [?] cần xác minh trên bản game hiện tại.

---

## 0. Dữ liệu phụ thuộc bản game (phải thu thập, không đoán)

Mỗi giá trị ghi rõ nguồn và ngày lấy. "Chưa có" khác với giá trị rỗng.

- [ ] Tên RemoteEvent / RemoteFunction (CommF_, các remote quest, fruit, raid) [?]
- [ ] Bảng quest theo level: NPC, QuestName, QuestLevel, tên mob, CFrame mob, CFrame NPC
- [ ] Danh sách đảo Sea 1 / Sea 2 / Sea 3: tên, CFrame
- [ ] Tên mob, tên boss, vị trí spawn, tên folder chứa (Workspace.Enemies, Workspace.Characters)
- [ ] Tên tool / skill / melee / sword / gun để mua, equip, mastery
- [ ] Danh sách trái và rarity, tên item trong Backpack/Character
- [ ] Đường dẫn GUI game cần đọc (level, beli, fragments, bounty, race, awakening)
- [ ] PlaceId của Sea 1 / 2 / 3 (và game chính)
- [ ] Cách lấy: Dex Explorer, SimpleSpy/remote spy, dump bảng quest, chụp CFrame tại chỗ

---

## 1. Nền tảng và kiến trúc

- [ ] Loader (loadstring) + file main, tách module theo nhóm tính năng
- [ ] Kiểm tra PlaceId, tự nhận Sea hiện tại, tắt tính năng không hợp Sea
- [ ] Chờ game load: game:IsLoaded, LocalPlayer, Character, HumanoidRootPart
- [ ] Xử lý respawn / chết: gắn lại character, dừng và chạy lại vòng lặp đúng cách
- [ ] Config tập trung (toggle, delay, khoảng cách, tốc độ tween) + lưu/đọc file
- [ ] Một "task manager": mọi auto dùng chung một hàng đợi ưu tiên để không đá nhau (vd: boss > raid > farm level)
- [ ] Mỗi vòng lặp có pcall, task.wait hợp lý, có cờ dừng sạch khi tắt toggle
- [ ] Autoexec an toàn (không chạy hai lần, kiểm tra getgenv flag)
- [ ] Log debug có thể bật/tắt
- [ ] Tương thích executor: kiểm tra hàm cần dùng (hookmetamethod, getgc, firesignal, writefile, request) trước khi bật tính năng liên quan [?]

## 2. Giao diện (UI)

- [ ] Chọn thư viện UI (Fluent / Rayfield / Orion / tự viết) và cố định phiên bản
- [ ] Tab: Main, Farm, Boss, Sea Event, Raid, Race, Items, Fruit, Player, Teleport, Visual, Misc, Settings
- [ ] Toggle, dropdown, slider, keybind, nút, label trạng thái
- [ ] Hiển thị trạng thái đang làm gì (đang farm gì, mục tiêu, thời gian)
- [ ] Nút ẩn/hiện UI, kéo thả, thu nhỏ
- [ ] Lưu cấu hình theo profile, nút reset

## 3. Lõi dùng chung (các auto đều gọi)

- [ ] Tween di chuyển theo tốc độ cấu hình, an toàn với đảo xa (tới điểm trung gian)
- [ ] Teleport giữa Sea / đảo (qua remote hoặc portal) [?]
- [ ] Noclip, giữ độ cao trên đầu mob, chống rơi / chống bị đẩy
- [ ] Bring mob (gom mob về một điểm) và chống mob reset
- [ ] Fast attack (tốc độ, độ trễ, kiểm tra tool đang cầm) [?]
- [ ] Auto equip vũ khí theo loại (Melee / Sword / Gun / Fruit) và xoay vòng
- [ ] Auto Buso Haki, Observation Haki, Ken
- [ ] Auto dùng skill Z/X/C/V/F theo toggle, kiểm tra cooldown và energy
- [ ] Chọn mục tiêu: mob gần nhất / theo tên / theo máu, bỏ mục tiêu chết hoặc biến mất
- [ ] Anti-AFK, anti-stuck (kẹt thì teleport lại)
- [ ] Tự bật PvP / tắt PvP khi cần [?]
- [ ] Tự hồi sinh vị trí, quay lại tác vụ đang làm sau khi chết

## 4. Farm

- [ ] Auto Farm Level (nhận quest theo level, farm, trả quest, lặp)
- [ ] Farm gần nhất (không quest)
- [ ] Farm Mastery: Fruit / Gun / Sword / Melee (đánh mob tới máu thấp rồi dùng skill)
- [ ] Farm Bone (Sea 3), Farm Cake / Candy (Sea 3), Farm Ectoplasm (Sea 2), Farm Material
- [ ] Farm Chest (nhặt rương), tự dừng khi đủ điều kiện
- [ ] Farm Fragment / Beli theo mục tiêu
- [ ] Auto Elite Hunter, auto Bartilo quest, auto Don Swan, các quest chuỗi

## 5. Boss

- [ ] Danh sách boss theo Sea, dropdown chọn
- [ ] Auto Boss (đã chọn / tất cả), kiểm tra boss đang spawn
- [ ] Auto Cake Prince, Dough King, Tyrant of the Skies, Soul Reaper, rip_indra [?]
- [ ] Quest boss nếu có, nhặt drop

## 6. Sea Event

- [ ] Sea Beast, Terrorshark, Piranha, Fish Crew, Ghost Ship
- [ ] Leviathan (săn, tim, gai)
- [ ] Auto mua / lái thuyền, tới vùng biển, né / dừng khi gặp event
- [ ] Prehistoric Island, Kitsune Island, Mirage Island (tìm đảo, nhặt Blue Gear, nhìn trăng) [?]
- [ ] Auto Dragon Dojo, Dragon Hunter / Blaze Ember [?]

## 7. Raid và Awakening

- [ ] Auto mua chip raid, chọn raid, bắt đầu raid
- [ ] Auto clear từng đảo trong raid, qua phòng
- [ ] Auto Awakening (thức tỉnh trái)
- [ ] Auto Dungeon / Legacy dungeon [?]

## 8. Race

- [ ] Auto Race V2 (Alchemist, 3 hoa, quest)
- [ ] Auto Race V3 (Bartilo / Wenlocktoad)
- [ ] Auto Race V4: Temple of Time, Mirror Fractal, Pull Lever, Trials, Full Moon check
- [ ] Auto buy Ancient One / Race Reroll [?]
- [ ] Kích hoạt / dùng skill race tự động

## 9. Item, Sword, Fighting Style, Gun, Accessory

- [ ] Auto mua Fighting Style (Dark Step, Electric, Water Kung Fu, Dragon Breath, Superhuman, Death Step, Sharkman Karate, Electric Claw, Dragon Talon, Godhuman, Sanguine Art)
- [ ] Auto lấy Saber, Pole, Midnight Blade, Shisui, Saddi, Wando, Dark Dagger, Hallow Scythe
- [ ] Auto Cursed Dual Katana (Tushita + Yama, quest chuỗi)
- [ ] Auto Soul Guitar, Skull Guitar, Bisento, Buddy Sword, True Triple Katana
- [ ] Auto Canvander, Dark Coat, Holy Torch, Rainbow Haki, Enhance Haki Colors
- [ ] Auto Craft (Dark Blade, Venom Bow, ...) [?]
- [ ] Mua đồ trong shop (Haki, Geppo, Soru, Buso, ...)
- [ ] Reroll Stat / Race / Haki Color [?]

## 10. Fruit

- [ ] Fruit Notifier (thông báo trái spawn)
- [ ] Auto nhặt trái (tween tới trái, nhặt, store)
- [ ] Auto Store Fruit vào kho
- [ ] Auto mua random fruit, mua fruit trong Blox Fruit Dealer / Gacha
- [ ] Auto lấy trái từ kho và ăn theo danh sách
- [ ] Teleport tới vị trí trái trên map
- [ ] ESP trái và hiện tên

## 11. PvP và Player

- [ ] Auto Bounty / Honor (tìm người, kiểm tra level range, đánh, đổi server khi hết mục tiêu)
- [ ] Aimbot skill (lock mục tiêu), aim fruit
- [ ] Kill aura, auto attack người gần
- [ ] Spectate, teleport tới người chơi, sao chép vị trí
- [ ] Walk speed, jump power, infinite jump, fly
- [ ] Infinite energy, no dash cooldown, god mode / anti-damage [?]
- [ ] Auto Safe Zone khi máu thấp, tự né khi bị đánh

## 12. Stats

- [ ] Auto phân điểm stat (Melee, Defense, Sword, Gun, Fruit) theo tỉ lệ cấu hình
- [ ] Hiển thị level, beli, fragments, bounty

## 13. Teleport

- [ ] Dropdown đảo theo Sea, teleport / tween tới
- [ ] Teleport NPC (Quest, Fruit Dealer, Haki, Sword Dealer, ...)
- [ ] Đổi Sea (Sea 1 → 2 → 3), tự hoàn thành điều kiện chuyển [?]
- [ ] Lưu / quay lại vị trí tùy chọn

## 14. Visual / ESP

- [ ] ESP người chơi (tên, máu, khoảng cách)
- [ ] ESP trái, rương, boss, NPC, đảo, flower, mirage
- [ ] Xóa hiệu ứng, giảm lag, FPS boost, xóa sương
- [ ] Hiện trăng (Full Moon) và phase

## 15. Server và Misc

- [ ] Server hop (ít người / nhiều người / ngẫu nhiên), tránh server đã vào
- [ ] Rejoin, tự rejoin khi bị kick
- [ ] Hop khi hết mục tiêu (fruit, boss, bounty)
- [ ] Webhook Discord: fruit, boss, rare drop, báo level
- [ ] Auto claim code, nhập code theo danh sách [?]
- [ ] Auto trade, auto accept [?]
- [ ] Kiểm tra update: so khớp phiên bản script với server

## 16. Phân phối và bảo vệ

- [ ] Hosting (GitHub raw / server riêng) + loader ngắn
- [ ] Key system nếu cần (kiểm tra HWID / key, hết hạn)
- [ ] Obfuscate / minify bản phát hành, giữ bản gốc riêng
- [ ] Số phiên bản, changelog, cơ chế báo lỗi
- [ ] Tách config khỏi code để update không mất cài đặt người dùng

## 17. Kiểm thử (làm trên từng Sea, từng bản game)

- [ ] Chạy từng toggle riêng, rồi bật nhiều toggle cùng lúc
- [ ] Chết giữa chừng, đổi server, rejoin, lag
- [ ] Chạy liên tục 1–2 giờ, theo dõi rò rỉ (connection, vòng lặp thừa)
- [ ] Kiểm tra từng mục [?] trên bản game hiện tại và ghi ngày xác minh
- [ ] Ghi lại những remote / đường dẫn đã đổi sau mỗi update game

---

## Thứ tự làm đề xuất

1. Mục 0 (thu thập dữ liệu) và mục 1, 3 (nền tảng + lõi)
2. Mục 2 (UI) cùng mục 4 (Auto Farm Level)
3. Fruit (10), Boss (5), Teleport (13), Server (15)
4. Stats (12), Player (11), Visual (14)
5. Raid, Race, Sea Event, Items (6–9)
6. Phân phối (16) và kiểm thử (17)
