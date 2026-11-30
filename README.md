# CFD_Pebblebed [blockage_cfd_작업기록.md](https://github.com/user-attachments/files/35597954/blockage_cfd_.md)
# FCC 페블베드 막힘(Blockage) CFD 작업 기록

최종 갱신: 2026-11-30 (KST). 새로 확인한 내용은 이 파일에 계속 덧붙인다.
표기: [확인] = 트랜스크립트, 설정 요약, report 파일로 직접 확인함. [미확인] = 아직 확인 안 함.

**새 대화에서 이어갈 때: 이 파일을 먼저 끝까지 읽을 것. 0번(목표와 맥락)과 11번(남은 일)이 출발점.**

---

## 0. 연구 목표와 맥락 (사용자가 하려는 것)

### 0.1 배경
- 홍성민 연구원님의 FCC 페블베드 막힘 연구(NTHAS14 발표, 논문 "Investigation on the Flow Redistribution due to Local Flow Blockage in FCC Pebble Bed; CFD Analysis with PIV Validation", 현재 Rev1)의 후행 연구. 사용자는 PIV 막힘 실험과 CFD 검증을 이어받음. 프로젝트 지침: 실험 관련이므로 엄격하게
- 선배 논문 핵심 방법: URANS (Fluent 2025R1, Coupled, 2차 upwind, bounded 2차 implicit, Δt 0.001 s, 0~1.0 s, 0.5~1.0 s 평균). GCI는 Realizable k-ε(3.21/7.18/11.78 M, ΔP GCI 4.17%, 체적평균 |V| 2.27%), Δt 민감도는 SST(0.002/0.001/0.0005). 5개 모델(Standard, RNG, Realizable k-ε EWT, Standard, SST k-ω)로 PIV 비교. 리뷰 코멘트에 "압력강하만으로 속도장 수렴을 말할 수 없다" 취지가 있어 Rev1에서 체적평균 속도 GCI 추가

### 0.2 이번 연구의 주제
- **막힘 아래 좌우 비대칭(원래 대칭이어야 할 채널 유량, 속도가 10% 넘게 차이)이 물리가 아니라 격자 때문(mesh-induced)임을 보이는 것**
- 계기: 기존 격자 SST에서 막힌 채널 22의 이웃 21은 +23.2%, 23은 +16.3%로 대칭이어야 할 유량 재분배가 달랐음
- 메인 비교: **SST k-ω 기존 격자(full domain) 대 SST k-ω 미러 격자(1/4 영역을 거울 복사한 D2 대칭 격자, 대칭 경계조건 아님)**. 미러 격자에서 편차 10.3% → 0.1%
- 이어서 다른 모델 소개: Realizable k-ε는 편차 작음(정상상태로 수렴, 와점성 큼), RSM 2차는 편차 가장 크고 SST와 같은 방향(방향이 같으므로 원인은 격자)
- 메커니즘 가설: SST(와점성 상한)와 RSM은 와점성이 작거나 없어 실효 Re가 높고 흔들림이 살아남아, 막힘 뒤 불안정한 흐름이 격자 배치의 작은 차이를 키움. 같은 단면 순간 와점성비가 SST 1~7, k-ε 23~120으로 확인(시간평균은 아직 없음)
- 기여 문구(학회용): 일반적인 격자 검증(GCI < 1%, 격자 품질 짝 차이 < 0.8%)으로는 페블베드 막힘 CFD의 10% 넘는 국부 편향을 못 잡으며, 출구 역류 결론이 +18%에서 +3.5%로 바뀜
- 위협 요소: 다공성 매질에서 물리적 대칭 깨짐(Srikanth et al., J. Fluid Mech. 929 (2021) A2, pore Re 37~100에서 분기). 미러 격자에서 순간값은 비대칭(약 2.3%)이고 평균만 대칭이므로 대칭에 갇힌 것은 아님. 최종 판정은 PIV(+X, −X 동시 측정)
- 이후 방향: 미러 격자로 결과 정리 → PIV 진행, 필요 시 poly-hexcore 격자, LES/nekRS(RTX 5070) 관심

### 0.3 목표 학회
- ANS 2027 Annual Meeting: summary 마감 2027-01-15, 통지 02-05, 수정본 02-26, 학회 2027-06-13~16, 1~4쪽, THD 세션(18b, 18d 후보)

### 0.4 사용자 작업 방식 (지켜야 할 것)
- 한국어 반말, 짧고 직접적으로. **가운뎃점(·) 절대 금지, 나열은 쉼표**
- 애매하면 묻기. 레퍼런스는 정확히, 한 번 더 검토. 코드는 한 번 더 검수
- 보고서는 간단하게, 최대 5쪽, 중요한 것만. 컨투어는 CFD-Post 화면과 같게(Ansys 무지개, Velocity W.Trnavg, top view, 같은 범위 −7.973~1.086)
- 계산 실행은 사용자가 직접 함. Fluent 설정 바꿀 때는 Data Sampling 항목과 Data File Quantities를 목록으로 먼저 보여주고 확인받을 것(2026-11-29 Δt 0.002 때 확인 안 하고 돌려서 지적받음)
- cdat는 CFD-Post 배치로 데스크톱에서 읽음 (`cfdpost.exe -batch <cse>`, Perl locale 경고는 무시해도 됨). 동시에 CFD-Post GUI나 Fluent를 띄우면 메모리 부족으로 배치가 죽을 수 있음

### 0.5 산출물 위치
- 이 기록: claude.ai 프로젝트 "Pebblebed CFD-PIV"의 `claude/blockage_cfd_작업기록.md` (데스크톱 바탕화면에 사본 `blockage_cfd_작업기록.md`)
- 보고서 PDF (데스크톱 Downloads에 전달된 것 + 최신본은 프로젝트에 업로드 권장):
  - `블로키지_좌우편차_격자검증_요약보고서_v5.pdf` (5쪽, 최신 2026-11-29). 아직 Δt 0.002, Coarse, 와점성비 비교 미반영 → v6에 넣을 것
  - `블로키지_좌우편차_격자검증_최종보고서_v3.pdf` (6쪽 긴 판)
  - `URANS_난류모델_EVM_RSM_정리.pdf` (EVM, RSM 2쪽 설명)
- 보고서 원본: 작업 환경 /home/claude/final/short.html (+ f_ansys.py, f_loc.py, f_bars.py, f_glob.py, f_time.py, f_method.py, data.py, 컨투어 CSV는 데스크톱 Downloads\contour_csv). 새 대화에서는 이 작업 환경이 없으므로 PDF와 이 md를 기준으로 다시 만들어야 함
- CFD-Post 스크립트: 데스크톱 Downloads의 `check4.cse`(최신 섹터 편차, 4개 케이스), `mirror_check2.cse`, `var_check.cse`, `export_contours_v5/v6.cse`

---

## 0.9 공통 조건

| 항목 | 값 |
|---|---|
| 형상 | FCC 4×4×7, 구슬 D = 20 mm, 접촉부 브릿지 d = 3 mm |
| 막힘 판 | z = 165.07~168.07 mm (두께 3 mm), 채널 22를 x, y = 20~40 mm 범위에서 완전히 막음. 채널 번호 11~33, 21이 −x 쪽 |
| 유체 | ρ = 1064.4 kg/m³, μ = 0.007743 Pa s |
| 입구 | 속도 0.655 m/s (−z 방향), Re 약 1800 |
| 출구 | 압력 0 Pa |
| 솔버 | Fluent 2025R1, 압력 기반, coupled, double precision |
| 기본 시간 설정 | Δt = 0.001 s, 스텝당 최대 20회 반복, 0~1.5 s 계산, 0.5 s에서 Data Sampling 켜고 0.5~1.5 s 평균 |
| report definition | pressure: inlet, outlet 면적평균 (per surface). wallshear: pebble_wall 면적평균. massflow: inlet + outlet |

## 0.95 2026-11-30 D 드라이브 정리 후 현재 위치 (사용자가 직접 재배치)

D:\ 최상위: `Blockage_3mm`, `Clean_3mm`, `coarse_blockage`, `Comparison_BlockageOnly`, `FCC_PIV`, `fine_blockage`, `Mesh_sensitivity`, `Timestep_sensitivity`, `내연구`

| 계산 | 현재 위치 |
|---|---|
| SST 기존 Medium 막힘 (Δt 0.001) | D:\Blockage_3mm\blockage_3mm_kwsst |
| SST 미러 | D:\Blockage_3mm\blockage_3mm_kwsst_mirror |
| Realizable k-ε EWT 막힘 | D:\Blockage_3mm\blockage_3mm_kepsilon_realizable_ewt |
| RSM bounded 2차 막힘 | D:\Blockage_3mm\blockage_3mm_RSM_bounded2nd (RSM 1차와 원본 dat는 Y:/Z: Pebblebed_blockage_3mm\Blocakge_RSM) |
| SST Δt 0.002 막힘 | D:\Timestep_sensitivity\0.002sec_blockage\Blockage_3mm_0.002sec (`final.cas/cdat` 2026-11-30 15:0x 내보냄 + `blk_dt0p002_final.cas.h5/dat.h5`) |
| SST Δt 0.0005 | D:\Timestep_sensitivity\0.0005sec_blockage (빈 폴더 상태 확인 필요) |
| SST Coarse 막힘 (본 계산) | D:\coarse_blockage (Z:\Chaehyeon\LIMJIHWAN\coarse_blockage_3mm\coarse_blockage 복사본, `final.cas/cdat`). 예전 데스크톱 중복본 D:\Coarse_3mm은 D:\ 목록에서 사라짐 |
| SST Fine 막힘 | D:\fine_blockage (현재 비어 있음, 계산은 워크스테이션 Y:\LIMJIHWAN\finecase_3mm_blockage) |
| SST 막힘 없음 Medium | D:\Clean_3mm\Clean_3mm_kwsst, Clean_3mm_kwsst_after1.5s |
| Standard k-ε EWT 막힘 없음 | D:\Clean_3mm\Clean_3mm_kepsilon_standard_ewt |
| Realizable k-ε 벽함수 막힘 없음 | D:\Clean_3mm\Clean_3mm_kepsilon_realizable_stdwallfn |
| **Realizable k-ε EWT 막힘 없음 (신규)** | D:\Clean_3mm\Clean_3mm_k-epsilon_realizable_ewt |

## 1. 격자

| 격자 | 셀 수 (clean / blockage) | CPG | 프리즘 층 | 첫 층 높이 | 표면 크기 (min ~ max) | 최소 OQ |
|---|---|---|---|---|---|---|
| Coarse | 2.20 M (clean) | 1 | 5 | 0.0169 mm | 0.0975 ~ 2.925 mm | 0.200 |
| Medium | 6,373,822 / 6,361,217 | 2 | 8 | 0.013 mm | 0.075 ~ 2.25 mm | 0.187 / 0.200 |
| Fine | 13.50 M (clean) | 3 | 12 | 0.010 mm | 0.0577 ~ 1.731 mm | 0.200 |
| Medium 미러 (blockage) | 6,766,528 | | | | | |

- 공통: polyhedra, 곡률 법선각 18°, 프리즘 성장률 1.2, 격자비 r32 = 1.425, r21 = 1.285
- Medium: 평균 OQ 0.959, 최대 종횡비 268, y+ 평균 0.44 (최대 1.39), 막힘 벽 y+ 0.19
- 미러 격자: 1/4 영역을 만들어 x, y로 거울 복사한 D2 대칭 격자. 대칭 경계조건이 아니라 전체 영역을 풀었음

## 2. GCI (막힘 없음, SST, 0.5~1.5 s 평균, Celik 2008)

| 변수 | Coarse | Medium | Fine | 비고 |
|---|---|---|---|---|
| ΔP [kPa] | 127.31 | 125.40 | 126.00 | 진동 수렴, R = −0.314, p = 3.53, GCI_med 0.76%, GCI_fine 0.42%, ΔP_ext 126.42 kPa. p를 2로 제한하면 GCI_med 1.85% |
| τw [Pa] (report 기준) | 321.23 | 331.10 | 336.09 | 단조 수렴, R = 0.51 |

- 선배 논문 Rev1: Realizable k-ε, 3.21/7.18/11.78 M, ΔP p = 1.87, GCI_med 4.17%. 체적평균 |V| 0.7367/0.7459/0.7496 m/s, p = 1.93, GCI_med 2.27%. 큰 값 4.17% 채택

## 3. 계산 목록

### 3.1 막힘 없음 (Clean)

| 이름 | 위치 | 모델 / 벽 처리 | 격자 | 상태 | ΔP (0.5~1.5 s) | τw report | τw Trnavg |
|---|---|---|---|---|---|---|---|
| SST Coarse | D:\Mesh_sensitivity | SST k-ω | Coarse | 완료 | 127.31 kPa | 321.23 | |
| SST Medium | D:\Clean_3mm\Clean_3mm_kwsst (`Pebblebed_4_4_7_medium-2-01500.cas/cdat`, `medium_final.cas/cdat`) | SST k-ω | Medium | 완료 | 125,410 Pa | 331.10 | 320.32 |
| SST Medium 1.5~3 s | D:\Clean_3mm\Clean_3mm_kwsst_after1.5s (`1.5to3sec.cas/cdat/dat`) | SST k-ω | Medium | 완료 | 125,456 Pa (1.5~3 s) | | 320.31 |
| SST Fine | D:\Mesh_sensitivity | SST k-ω | Fine | 완료 | 126.00 kPa | 336.09 | |
| k-ε (Y:) | Y:\LIMJIHWAN\cleancase_3mm_kepsilon_realizable_ewt (`final0.5to1.5sec.cas/cdat`, `kepsilon-4-01500.dat`). D:\Clean_3mm\Clean_3mm_kepsilon_standard_ewt에 복사본 | **Standard k-ε + EWT** [확인: 모델 트리 "Standard k-e, Enhanced Wall Fn". 폴더 이름과 다름, 사용자도 알고 있음] | Medium 6,373,822 | 완료, 정상상태 | 129,688 Pa (std 4.6) | 324.98 | |
| **Realizable k-ε EWT (신규)** | D:\Clean_3mm\Clean_3mm_k-epsilon_realizable_ewt (`cleancase-5-01500.cas/cdat`, dat 00250~01500, report `*-rfile.out` 0~1.477 s + `*_1251.out` 1.251~1.5 s) | **Realizable k-ε + EWT** [확인: 트랜스크립트, GUI에서 Realizable 선택 후 모델 트리 "Realizable k-e, Enhanced Wall Fn"] | Medium 6,373,822 | 완료, 정상상태 (압력 std 0.001 Pa) | **130,193 Pa** | **317.08** | |
| k-ε (D:) | D:\Clean_3mm\Clean_3mm_kepsilon_realizable_stdwallfn (`Final_reabliable_URANS.cas/cdat`, 원래 D:\Pebblebed_Clean_realizable_URANS) | **Realizable k-ε + Standard Wall Function** [확인: 모델 트리] | Medium 6,373,822 | 완료, 정상상태 | 140,219 Pa (std 0.04) | 421.81 | |

- 두 막힘 없음 k-ε 모두 0.5 s에서 Data Sampling을 켬 [확인]
- 막힘 k-ε(Realizable + EWT)와 짝이 맞는 막힘 없음 계산: 2026-11-30 완료 (위 신규 행)
  - 경과 (THINK-ws2): 막힘 없음 Standard 케이스 읽기 → Realizable 선택, EWT 유지 → hybrid 초기화 → 0~0.5 s 샘플링 끔, 0.5 s에서 켬 → 1.477 s까지 진행 후 세션 종료 → 1.25 s 데이터(`cleancase-4-01250.dat`)에서 재시작해 1.5 s 완료 → cas/cdat, cgns 내보냄
  - 시간 차분, Δt, 반복 수는 원래 케이스 그대로 (bounded 2차, 0.001 s, 20회). Sampling Interval은 GUI에서 바꾼 기록 없음
  - **k-ε 막힘 효과 (같은 Realizable EWT끼리): ΔP 130,193 → 139,073 Pa (+6.82%), τw 317.08 → 326.37 Pa (+2.93%)**. SST는 +7.8%, +3.8%

### 3.2 막힘 있음 (Blockage 3 mm)

| 이름 | 위치 | 모델 / 벽 | 시간 차분 | 격자 | 상태 | ΔP (0.5~1.5 s) | τw report | τw Trnavg |
|---|---|---|---|---|---|---|---|---|
| SST 기존 | D:\Blockage_3mm\blockage_3mm_kwsst (`Blockage_after0.5.gz-4.cas.h5`, dat 00600~01400, `...-01400.cas/cdat`, 0~0.5 s는 `Pebblebed_4_4_7_medium.gz-3-00500.dat.h5`) | SST k-ω | bounded 2차 [확인: 설정 요약] | Medium | 완료 | 135,156 Pa (report) / 135,154 Pa (Trnavg) | 343.63 | 332.32 |
| SST 미러 | D:\Blockage_3mm\blockage_3mm_kwsst_mirror (`full_mirrored_blockage.cas/cdat`) | SST k-ω | | 미러 6.77 M | 완료 | 134,652 Pa (report: inlet+outlet 합친 면적평균 ×2) | 343.47 | 331.06 |
| Realizable k-ε | Y:\...\Pebblebed_blockage_3mm\Blockage_Kepsilon (`Final_Kepsilon_EWT.cas/cdat`, `blockage_realizable-9-*.dat`) D:\Blockage_3mm\blockage_3mm_kepsilon_realizable_ewt에 복사본 | **Realizable k-ε + EWT** [확인: 설정 요약] | **bounded 2차** [확인], 공간 2차 | Medium | 완료, 정상상태 (ΔP 139,072.90~139,072.92) | 139,073 Pa | 326.37 | |
| RSM 시간 1차 | Y:\...\Blocakge_RSM (`Final.cas/cdat` 8.2 GB, report `pressure-rfile.out` 0~1.5 s) | RSM (Stress-BSL) | **1차 implicit** [확인: 설정 요약], 공간 2차 (압력 2차, 운동량, ω, 레이놀즈 응력 2차 upwind) | Medium | 완료, 보고서에서 제외 | 136,250 Pa (std 45, 거의 정상상태) | 342.71 | 342.51 (cdat) |
| RSM 시간 2차 | Y:\...\Blocakge_RSM (`blockage_rsm-8.cas`, `blockage_rsm-8-00750~01500.dat`, `blockage_rsm_3mm_final.cas/cdat` 1.79 GB). D:\Blockage_3mm\blockage_3mm_RSM_bounded2nd에 복사본 | RSM (Stress-BSL) | **bounded 2차** [확인: 트랜스크립트, 설정 요약], 공간 2차 | Medium | 완료 | **136,170 Pa** (`01500.dat` Fluent 평균 통계, 샘플링 1.0 s 확인) | 342.78 (0.5~0.871 s만) | 332.58 |
| SST Coarse | D:\Coarse_3mm (`Blockage-1/2/3.cas.h5`, dat 00250~01000, report `*_1_1.out`) | SST k-ω | bounded 2차 (0.298 s쯤 Transient Formulation 변경 기록) | Coarse | **데스크톱 사본은 멈춤** (사용자: Coarse 막힘 본 계산은 워크스테이션에서 돌리는 중, 위치 미확인. Y:\LIMJIHWAN\coarse_blockage_3mm은 비어 있음). 데스크톱 D:\Coarse_3mm은 1.011 s에서 스텝 중간에 끊김 (2026-11-27 23:11). 11-28에 01000 dat를 열어보기만 함. **0.5 s에서 Sampling Interval을 1000으로 설정** → 0.5~1.0 s 통계는 사실상 1개 샘플. 다시 돌릴 때 interval 1, 통계 초기화 필요 | | | |
| SST Fine | Y:\LIMJIHWAN\finecase_3mm_blockage (`Blockage-1/2.cas.gz`, `Blockage-2-00750.dat.gz`) | SST k-ω | bounded 2차 [확인] | Fine | 진행 중. 2026-11-29 15시 0.793 s, 스텝당 약 5분, 12월 2일쯤 완료 예상 | 0.5~0.793 s 잠정 133,930 Pa | 0.5~0.793 s 잠정 345.94 | |
| SST Δt 0.002 | D:\Timestep_sensitivity\0.002sec_blockage\Blockage_3mm_0.002sec (`run_dt_pyfluent_v2.py`) | SST k-ω | bounded 2차 | Medium | 진행 중. 2026-11-29 14시 1.068 s, 11월 30일 오후 1~2시 완료 예상 | | | |
| SST Δt 0.0005 | Y:\LIMJIHWAN\Pebblebed_blockage_3mm_0.0005sec (시작 파일만) | SST k-ω | | Medium | 시작 전 | | | |
| 막힘 4 mm | Y:\LIMJIHWAN\Pebblebed_blockage_4mm | | | | 트랜스크립트만 있음 | | | |
| LES | Y:\...\Pebblebed_blockage_3mm\Blockage_LES | | | | 빈 폴더 | | | |

## 4. 계산별 세부 기록

### RSM
- 1차 계산 (2026-10-05 시작, 트랜스크립트 `fluent-20261005-150116-12192.trn`): k-ε `secondorder.cas`에서 시작. RSM으로 바꾸면서 ω와 레이놀즈 응력의 공간 차분을 다시 지정. 0~0.5 s 샘플링 꺼짐, 0.5 s에서 켬. `rsm-7-00500.dat`는 샘플링 켜기 직전에 저장되어 통계 없음. 1.5 s까지 돌리고 `Final.cas/cdat` 저장
- 2차 계산 (2026-11-09 시작, 트랜스크립트 `secondonerdertranseint\fluent-20261109-181626-392.trn`): `Final.cas` + `rsm-7-00500.dat`에서 재시작, Transient Formulation을 3번째 항목(bounded 2차)으로 변경. 통계는 0.5 s부터 쌓임. 트랜스크립트와 report 파일(`*_501.out`)이 0.871 s에서 동시에 끊겼지만 계산은 1.5 s까지 진행되어 `01000`, `01250`, `01500.dat` 저장
- `01500.dat` 확인 (2026-11-29, `rsm_dp_check.jou`): flow time 1.5, delta-time-sampled 1, 순간 입구 압력 135,085.06 Pa (cdat 값과 같음), 평균 입구 압력 136,168.95 Pa, 평균 출구 −1.03 Pa, 평균 벽전단 332.58 Pa
- 보고서에 예전에 쓴 RSM 135,085 Pa는 1.5 s 순간값이었음. v4에서 136,170 Pa로 교체

### SST Δt 0.002
- 시작: `Blockage_after0.5.gz-4.cas.h5` + `Pebblebed_4_4_7_medium.gz-3-00500.dat.h5` (0.5 s, 500 스텝, Δt 0.001)
- 0.5→0.7 s 적응 (100 스텝), 0.7 s에서 `/solve/initialize/init-flow-statistics`, 0.7→1.7 s 평균 (500 스텝). 250 스텝마다 자동 저장 (`blk_dt0p002-4-00750.dat.h5` 생성 확인). 최종 `blk_dt0p002_final`
- 샘플링: interval 1, flow shear stresses, wall statistics 켬. zone dataset: static pressure (blockage_wall, pebble_wall), k (fluid), wall shear, y+ (Mean, RMS). 와점성비 없음. 기본 항목으로 U, V, W, 압력 Mean, RMS 쌓임
- Data File Quantities는 스크립트에서 건드리지 않음 (원래 케이스 설정 그대로)
- 스텝당 반복 19~20회로 거의 상한, 스텝 끝 continuity 중간값 9e-4. 원래 0.001 s 계산과 같은지 비교 필요
- 점 모니터 (z = 160 mm, x 또는 y = 20, 40 mm): +x/−x 비율이 처음부터 1.51로 고정, +x와 +y가 같음, 속도 0.01~0.05 m/s. 점 위치가 부적절해서 비대칭 판단에 쓰지 않음. 섹터 평균으로 비교할 것

### SST Δt 0.002 결과 (2026-11-30 완료)
- 1.7 s 도달, 총 44.7 h (적응 0.2 s에 7.8 h). 최종 `D:\Timestep_sensitivity\0.002sec_blockage\Blockage_3mm_0.002sec\blk_dt0p002_final.cas.h5/.dat.h5` (14:0x 저장)
- report 0.7~1.7 s 평균 vs Δt 0.001 (0.5~1.5 s):
  - ΔP 135,252 Pa (std 133) vs 135,156 Pa (std 474) → +0.07%
  - τw 343.47 Pa (std 0.26) vs 343.63 Pa (std 0.51) → −0.05%
  - 평균 구간 반으로: 0.7~1.2 s 135,217, 1.2~1.7 s 135,286 Pa
  - **압력 흔들림 표준편차가 Δt 0.001의 28%로 줄어듦** → Δt 0.002는 흔들림을 눌러 줌. 평균값은 같지만 비정상 흐름 성격이 바뀌었으므로 좌우 편차, RMS 비교가 필수
- 섹터 편차 비교 완료 (2026-11-30, `check4.cse` → `Downloads\check4_report.txt`, 같은 정의: W.Trnavg 섹터 평균, 반지름 20 mm, 축 x = y = 30 mm)

| 단면 | Δt 0.001 devX / devY (부호 X, Y) | Δt 0.002 devX / devY (부호) | Coarse devX / devY (부호) | 막힘 없음 Realizable k-ε EWT |
|---|---|---|---|---|
| z = 160 | 10.3 / 3.8% (−0.246, +0.095) | 9.1 / 3.4% (−0.219, +0.085) | 9.3 / 12.5% (−0.225, +0.308) | 0.1 / 0.7% |
| z = 150 | 2.1 / 6.3% (−0.053, −0.148) | 1.1 / 3.2% (+0.028, −0.074) | 10.0 / 1.0% (+0.240, −0.024) | 0.1 / 0.8% |
| z = 140 | 8.6 / 7.8% (−0.217, −0.184) | 1.6 / 1.7% (−0.043, +0.042) | 1.3 / 11.8% (−0.032, −0.322) | 2.9 / 0.4% |

  - Δt 0.002: 막힘 바로 아래(z = 160) 비대칭이 크기와 방향 모두 거의 그대로. 하류(150, 140)는 크게 줄어듦. W RMS는 0.04~0.29 m/s로 Δt 0.001(0.16~0.93)보다 크게 작음
  - Coarse: 비대칭 크기는 비슷하거나 더 큼(최대 12.5%), 방향은 단면마다 일부 다름 (격자가 다르면 편향 패턴도 다름). RMS가 0이 아니므로 샘플링은 정상 작동(interval 1000 문제 없음)
  - 막힘 없음 Realizable k-ε EWT: 대칭(≤2.9%), RMS 0 (정상상태)
  - **SST 기존 격자 순간 와점성비(1.5 s):** z = 160: 1.1~2.1, z = 150: 5.2~7.1, z = 140: 5.3~5.8. 막힘 없음 Realizable k-ε: 31~33, 120~123, 96~101. 막힘 Realizable k-ε(이전 점검): 23~24, 106~117, 99~102 → 같은 단면에서 SST가 k-ε보다 약 10~20배 작음 (순간값). SST Δt 0.002: 1.2~2.1, 5.2~7.3, 5.0~5.7. Coarse SST: 0.3~0.6, 3.1~5.4, 2.7~4.3
- 전체 값 (CFD-Post 평균장): ΔP 135,154 / 135,250 / 135,285 / 130,191 Pa (0.001 / 0.002 / Coarse / 막힘 없음 RKE). Wall Shear.Trnavg 332.3 / 341.3 / 325.4 / 317.1 Pa. 역류 부피 합계 4.68e-5 / 5.23e-5 / 5.91e-5 / 3.90e-5 m³ (출구 3.28e-5 / 3.72e-5 / 4.36e-5 / 2.43e-5)
- 통계 수렴 (report, 평균 구간을 반, 4등분으로 나눠 비교):
  - Δt 0.001: ΔP 반쪽 135,142 / 135,170 Pa (0.021%), 4등분 135,137~135,172. τw 반쪽 343.57 / 343.70 (0.035%). 순 질량유량 평균 −2.0e-5 kg/s (std 1.2e-3, 최대 3.2e-3)
  - Δt 0.002: ΔP 반쪽 135,217 / 135,286 Pa (0.051%), 4등분 135,181~135,310. τw 반쪽 343.40 / 343.54 (0.042%). 순 질량유량 평균 −9.1e-6 kg/s (std 1.5e-4, 최대 6.0e-4)
  - 마지막 10% 구간에서 누적평균 변화: ΔP 0.006% (0.001), 0.0004% (0.002)
- Trnavg 벽전단과 report 벽전단의 차이: Δt 0.001 3.4%, Δt 0.002 0.6% → 차이의 원인이 흔들림(크기의 평균과 평균의 크기 차이)임이 확인됨

### SST Fine 막힘
- 트랜스크립트 `fluent-20261126-230819-4380.trn`: 0~0.5 s 후 0.5 s에서 Data Sampling 켬, Zone-Specific Sampling 항목 여러 개 (번호만 기록됨), Data File Quantities 여러 개 선택. 1000 스텝 추가 계산 (1.5 s까지)
- 샘플링 간격은 GUI에서 바꾼 기록 없음 (기본값 1로 추정, 최종 파일에서 확인할 것)
- report 파일은 Y: 네트워크 드라이브라 mtime이 갱신 안 되어 보일 수 있으나 내용은 계속 기록됨

## 5. 좌우 편차 (W.Trnavg 섹터 평균, 거울 짝 차이 %)

| 계산 | z = 160 X / Y | z = 150 X / Y | z = 140 X / Y |
|---|---|---|---|
| SST 기존 | 10.3 / 3.8 | 2.1 / 6.3 | 8.6 / 7.8 |
| SST 미러 | 0.1 / 0.8 | 0.0 / 0.0 | 0.1 / 0.2 |
| Realizable k-ε | 0.2 / 2.1 | 0.3 / 1.1 | 2.7 / 1.1 |
| RSM 시간 2차 | 16.8 / 5.7 | 4.1 / 4.6 | 8.8 / 7.3 |
| RSM 시간 1차 | 13.1 / 7.9 | 4.6 / 1.9 | 2.2 / 5.5 |
| Standard k-ε 막힘 없음 | 0.2 / 0.7 | 0.2 / 1.0 | |

- 거울 위치 속도 차이 중앙값 (m/s), z = 167 / 160: SST 기존 0.36 / 0.54, SST 미러 0.001 / 0.003, k-ε 0.06 / 0.06, RSM 2차 0.29 / 0.48
- SST 미러 1.5 s 순간 압력: 짝끼리 약 2.3% 차이 (통계적으로 대칭, 대칭에 갇힌 것 아님)

## 5.5 채널 11~33 개별 평균 질량유량 [확인: `extract_channel_flow.cse` → `channel_massflow_4cases.csv`, 2026-11-30]

- 정의: 평가면 z = 194.85(상류), 166.57(막힘 단면), 138.28 mm(하류)에서 3×3 부수로(경계 x, y = 20, 40 mm)별 `Velocity W.Trnavg` 면적적분 × ρ(1064.4 kg/m³), 하향(−z) 양수 기준
- 전체 단면 총 질량유량: 2.485~2.507 kg/s, z = 166.57 mm에서 채널 22 유량 0 확인
- **막힘 단면 (z = 166.57 mm) 채널별 질량유량 [kg/s] 및 거울 짝 편차**:

| 계산 | 21 (−X) | 23 (+X) | X 편차 (21 vs 23) | 12 (−Y) | 32 (+Y) | Y 편차 (12 vs 32) | 모서리 11 / 13 / 31 / 33 (편차) |
|---|---|---|---|---|---|---|---|
| SST 미러 | 0.3277 | 0.3277 | 0.01% | 0.3407 | 0.3404 | 0.09% | 0.2900 / 0.2900 / 0.2900 / 0.2900 (0.02%) |
| Realizable k-ε EWT | 0.3261 | 0.3257 | 0.13% | 0.3261 | 0.3252 | 0.27% | 0.2988 / 0.2995 / 0.2997 / 0.2988 (0.30%) |
| SST 기존 | 0.3365 | 0.3135 | 7.07% | 0.3215 | 0.3245 | 0.92% | 0.2904 / 0.3036 / 0.2957 / 0.2989 (4.45%) |
| RSM 시간 2차 | 0.3344 | 0.3129 | 6.62% | 0.3234 | 0.3257 | 0.72% | 0.2921 / 0.3008 / 0.2957 / 0.3010 (3.00%) |

- **상류 (z = 194.85 mm) 거울 짝 편차 (X / Y)**: SST 미러 0.00 / 0.02%, k-ε EWT 0.06 / 0.18%, SST 기존 0.97 / 0.36% (21 > 23), RSM 2차 0.82 / 0.47% (21 > 23)
- **하류 (z = 138.28 mm) 거울 짝 편차 (X / Y)**: SST 미러 0.01 / 0.01%, k-ε EWT 0.24 / 0.30%, SST 기존 1.40 / 4.08%, RSM 2차 2.82 / 0.83% (채널 22 회복 유량: 미러 0.2852, 기존 0.2845, RSM 2차 0.2812, k-ε 0.2810 kg/s)
- 결론: 서로 다른 난류 모델(SST 기존, RSM 2차)이 막힘 단면에서 같은 방향(21 > 23, 약 7%)으로 유량을 쏠리게 하며, 미러 격자에서는 0.01%로 완전히 사라짐

## 6. 막힘 효과 (막힘 없음 SST 대비)

| 변수 | SST 기존 | SST 미러 |
|---|---|---|
| ΔP | +7.8% | +7.4% |
| τw (report 기준) | +3.8% | +3.7% |
| 막힘 아래 역류 부피 | +3.6% | +3.4% |
| 구슬층 전체 역류 부피 | +4.5% | +3.0% |
| 출구 빈 공간 역류 부피 | +18.1% | +3.5% |

역류 부피 [m³] (W.Trnavg): clean 합계 4.12e-5 (상류 2.39e-6, 막힘 아래 1.088e-5, 구슬층 1.324e-5, 출구 2.780e-5) | SST 기존 4.68e-5 (2.58e-6, 1.127e-5, 1.384e-5, 3.284e-5) | SST 미러 4.34e-5 (2.39e-6, 1.1246e-5, 1.3637e-5, 2.8786e-5) | k-ε 3.97e-5 | RSM 2차 4.33e-5

## 7. 변수 저장 현황

| 계산 | 평균 U, V, W | 평균 압력 | 와점성비 |
|---|---|---|---|
| SST 기존 cdat (`...-01400.cdat`, flow time 1.5) | 있음 (+RMS) | 있음 (Pressure.Trnavg) | **순간값만 있음** (Eddy Viscosity Ratio, fluid 체적평균 21.79). 평균(Trnavg) 없음. k, ε, ω 순간값 있음, k 평균은 CFD-Post 이름으로 안 잡힘 |
| SST 미러 cdat | 있음 (+RMS) | 없음 (순간 압력만) | 없음 (k, ε 순간값과 Wall Shear.Trnavg 331.1은 있음) [확인: var_check_sst 2026-11-29] |
| Realizable k-ε cdat | 있음 | 있음 | 순간값 있음 (정상상태라 평균과 같음). z=160: 23~24, z=150: 106~117, z=140: 99~102 |
| Standard k-ε 막힘 없음 cdat | 있음 | 있음 | 순간값 z=160: 25, z=150: 53 |
| RSM 1차 cdat | 있음 | 있음 | 순간값 z=160: 1.7~3.3, z=150: 8~10 |
| RSM 2차 cdat | 있음 (0.5~1.5 s 확인) | cdat엔 없음, `01500.dat`엔 있음 | 없음 |

- 시간평균 와점성비는 어느 계산에도 없음 (zone dataset에 넣지 않았음). SST에서 필요하면 1.5 s 데이터에서 이어 돌리며 dataset 추가 후 0.3 s 평균
- RSM은 운동량에 와점성을 쓰지 않으므로 와점성비 비교는 SST와 k-ε 위주로

## 8. 값의 기준 (혼동 주의)

- τw report 기준: 매 스텝 |τw|를 면적평균한 뒤 시간평균. GCI 표와 보고서는 이 기준
- τw Trnavg 기준: CFD-Post 평균장(Wall Shear.Trnavg) 면적평균. report 기준보다 약 3.4% 작음
- ΔP는 두 기준이 사실상 같음 (SST 기존 135,154 대 135,156 Pa)
- SST 미러 report 압력은 inlet과 outlet을 한 번에 면적평균한 값이라 ×2 해야 ΔP (입출구 면적 같음)

## 8.5 막힘 없음 Realizable k-ε + EWT 새로 만들기 (2026-11-29)

- `make_clean_rke_ewt.jou`, `run_make_clean_rke_ewt.bat` 전달. Y:\LIMJIHWAN 아래 새 폴더에 넣고 실행
- 내용: `final0.5to1.5sec.cas`(Standard EWT) 읽기 → `ke-realizable` 켬 → EWT 유지 → data sampling 끔 시도 → 자동저장 이름 `clean_rke_ewt` → hybrid 초기화 → summary 출력 → `clean_rke_ewt_init.cas/dat` 저장
- 실행은 사용자가 다른 워크스테이션에서 직접 함
- 나머지 설정(Δt 0.001, bounded 2차, 공간 2차, 20회, 경계조건, report 파일)은 원래 케이스 그대로. 0.5 s에서 샘플링 켜고 0.5~1.5 s 평균하는 기존 방식대로 돌릴 것
- GCI 격자 위치: D:\Mesh_sensitivity\New GCI (Coarse clean 관련 cas/dat, report), D:\Mesh_sensitivity\GCI\New_GCI\Fine_Solver_20260912 (Fine clean URANS)

## 8.6 막힘 없음 RSM (2026-11-29 사용자 결정: 막힘 효과 서술용으로 필요)

막힘 RSM 2차의 실제 경로 [확인: 트랜스크립트, 설정 요약]
- 1차 계산: 막힘 k-ε `secondorder.cas` → Viscous를 Reynolds Stress, Stress-BSL로 변경 → 레이놀즈 응력 공간 차분 2차 upwind → 시간 차분은 케이스에 있던 1차 implicit 그대로 → hybrid 초기화 → 0~0.5 s 샘플링 끔 → 0.5 s `rsm-7-00500.dat`
- 2차 계산: 0.5 s 데이터에서 Transient Formulation을 bounded 2차로 바꿔 재시작, 0.5~1.5 s 샘플링
- RSM 1과 2의 Solver Settings는 시간 차분만 다르고 동일: Δt 0.001, 20회, coupled (Courant 200), explicit momentum/pressure 0.75, ω 0.8, 레이놀즈 응력 0.5, 난류 점성 1, 공간 차분 압력 Second Order, 나머지 Second Order Upwind

막힘 없음 RSM은 같은 경로로 돌리기로 안내 (0~0.5 s 1차 implicit, 0.5 s부터 bounded 2차 + 샘플링). 시작 케이스는 막힘 없음 Medium (Y:\LIMJIHWAN\cleancase_3mm_kepsilon_realizable_ewt\final0.5to1.5sec.cas 등)

## 8.6b D:\Coarse_3mm 상세 (2026-11-30, 트랜스크립트 `fluent-20261126-132911-3236.trn` 확인)

- 2026-11-26 13:29 이 데스크톱에서 시작. `D:\Mesh_sensitivity\New GCI\Pebblebed_4_4_7_coarse.cas.gz`의 Watertight 메싱 설정을 불러와 `Blockage.scdocx`(막힘 형상)로 다시 격자 생성 → `Blockage.msh.h5`
- 격자: **2,264,228셀**, 최소 OQ 0.155 → 품질 개선 후 0.200
- 설정: Transient, 입구 0.655 m/s, hybrid 초기화, Δt 0.001. 0~0.046 s는 SIMPLE + 1차 시간, 0.046 s에서 Coupled(목록 4번째) + Transient Formulation 3번째 항목(bounded 2차)으로 변경. 잔차 열이 k, omega라 k-ω 계열(모델 트리 이름은 기록 없음)
- report: pressure (inlet, outlet, per surface), massflow (경계 2개). **wallshear는 Area-Weighted Average를 만들면서 Field Variable을 안 바꿔서 실제로는 표면 3번의 정압 평균**임 (값 약 61 kPa). Coarse 벽전단은 이 report로 쓸 수 없음
- 0.5 s에서 Data Sampling 켬, **Sampling Interval 1000** → 통계 무효
- 1.011 s에서 스텝 중간에 끊김 (2026-11-27 23:11). 11-28에 01000 dat 열어보기만 함
- report 기준 ΔP: 0.5~1.011 s 평균 135,293 Pa (std 481), 0.3~0.5 s 평균 135,268 Pa. (Medium 135,156 Pa)
- cdat 없음: 자동저장은 `.cas.h5/.dat.h5`만 만들고 `.cas/.cdat`는 계산 후 수동 내보내기로 만든 것이라서
- 사용자: Coarse 막힘 본 계산은 워크스테이션에서 진행 → 확인함 (아래)

### Coarse 막힘 본 계산 (THINK-ws2, 2026-11-30 확인)
- 위치: NAS `Z:\Chaehyeon\LIMJIHWAN\coarse_blockage_3mm\coarse_blockage` (데스크톱 Z: = 워크스테이션 Y: 같은 NAS). 실행은 ws2 로컬 `C:\Users\Thinkstation2\Desktop\LJH\coarse_blockage`에서 하고 NAS로 복사
- 시작: 데스크톱 계산의 `Blockage-2.cas.h5` + `Blockage-2-00500.dat.h5` (0.5 s, 데스크톱에서 interval 1000을 넣기 전 저장본)에서 2026-11-28 14:09 재시작
- 0.5 s에서 Data Sampling 켬. Sampling Options 창은 열고 취소 (interval 값은 케이스 그대로, 1일 것으로 추정, `coarse_check.jou`로 확인 예정). zone dataset 여러 개 + Data File Quantities 여러 개 선택. 점 모니터 w_points (w_px, w_mx, w_py, w_my) 추가
- 0.5 → 1.5 s 완료. 자동저장 `Blockage-3-00750~01500.dat` (legacy), `Blockage-3.cas`, 최종 `final.cas/cdat/cst` (2026-11-29 14:4x 저장)
- report 0.5~1.5 s 평균: ΔP 135,286 Pa (std 467, Medium 135,156 대비 +0.1%), massflow 순 −1e-5 kg/s
- **wallshear report는 데스크톱 케이스와 같은 정의라 실제로는 정압 평균 (60,886 Pa)** → Coarse 벽전단은 final.cdat에서 CFD-Post로 뽑아야 함

## 8.7 D 드라이브 폴더 이름 정리 (2026-11-30)

이름만 바꿈, 이동 삭제 없음 (`rename_blockage_folders.bat`):
- D:\Clean_3mm\Clean_3mm_kepsilon_realizable_ewt → `Clean_3mm_kepsilon_standard_ewt` (사용자가 직접 변경)
- D:\Clean_3mm\Clean_3mm_kepsilon_standardwallFn → `Clean_3mm_kepsilon_realizable_stdwallfn`
- D:\Blockage_3mm\blockage_3mm_kepsilon_ewt → `blockage_3mm_kepsilon_realizable_ewt`
- D:\Blockage_3mm\blockage_3mm_RSM → `blockage_3mm_RSM_bounded2nd`
- Y: 쪽 폴더 이름은 그대로 (Y:\LIMJIHWAN\cleancase_3mm_kepsilon_realizable_ewt는 실제 Standard EWT)
- 사용자가 같은 시각 D:\에 `fine_3mm`, `Timestep_sensitivity`, Clean_3mm과 Blockage_3mm 안에 `새 폴더`를 만들고 정리 중. 정리 끝나면 경로 다시 확인할 것
- 데스크톱 Downloads의 `var_check.cse` 경로도 새 이름으로 수정함

## 9. 보고서 버전

- `블로키지_좌우편차_격자검증_요약보고서_v5.pdf` (5쪽, 최신, 2026-11-29): 방법 표 시간 차분 정정 (k-ε bounded 2차, RSM 0.5 s까지 1차 후 재시작), 6장에 난류 점성비가 순간값뿐이라는 주의 추가, 요약의 k-ε 설명을 '정상상태 수렴'으로 완화, 7장 다음 단계 표를 현재 진행 상황으로 갱신
- `블로키지_좌우편차_격자검증_요약보고서_v4.pdf` (5쪽): RSM ΔP 136,170 Pa로 교체, τw를 report 기준으로 통일, 그림 6 갱신
- v3까지: RSM ΔP를 1.5 s 순간값으로 썼고 τw 기준이 섞여 있었음

## 10. 스크립트, 저널

| 파일 | 위치 | 용도 |
|---|---|---|
| `run_dt_pyfluent_v2.py` | D:\Timestep_sensitivity\0.002sec_blockage\Blockage_3mm_0.002sec | Δt 변경 재시작 (--stage check/run, --dt, --t-adapt, --t-avg, --save-every) |
| `rsm_dp_check.jou`, `run_rsm_dp_check.bat` | Y:\...\Blocakge_RSM | RSM `01500.dat` 평균 압력, 벽전단 |
| `run_model_check2.bat`, `mc_*.jou` | Y:\LIMJIHWAN | 케이스별 `/report/summary` (모델, 시간 차분, 공간 차분, Δt) |
| `var_check.cse`, `var_check_coarse.cse` | 데스크톱 Downloads | cdat 변수 목록 (아직 안 돌림) |
| `export_contours_v4~v6.cse`, `mirror_check2.cse`, `inst_check.cse` | 데스크톱 Downloads | 컨투어 CSV, 섹터 편차, 순간값 점검 |
| `extract_channel_flow.cse`, `run_channel_flow.bat`, `channel_massflow_4cases.csv` | GitHub `CFD_Pebblebed` (`D:\Comparison_BlockageOnly\CFD_Pebblebed`) | 4개 막힘 케이스 평가면(194.85, 166.57, 138.28 mm) 채널 11~33 평균 유량 추출 및 결과 CSV |

## 10.5 Δt 민감도 방법론: 선배 논문 Rev1 3.4절과 비교 (2026-11-30)

- 선배: SST k-ω(가장 민감, 보수적), 막힘 없음 PIV 케이스 Re 2,689, Δt 0.002/0.001/0.0005, 평균 0.5~1.0 s(500 스텝), 변수는 측정 평면 공간평균 시간평균 속도와 u′rms, v′rms. 결과 0.002→0.001: U 0.7034→0.7048, u′rms 0.1338→0.1412, v′rms 0.1114→0.1237. 0.001→0.0005: U +0.14%, u′rms +3.5%, v′rms +6.7% → PIV-CFD 차이(약 30%)보다 작아 0.001 채택. 체적평균 쿠란 수 1.46 (t = 1.0 s) 기재. 시작 방식(독립 계산인지 재시작인지)은 논문에 없음
- 나: 같은 SST, 막힘 케이스, 0.002는 0.5 s 해에서 재시작 + 0.2 s 적응 후 통계 초기화, 평균 1.0 s. 전체 값 차이 0.1% 미만이지만 막힘 아래 RMS는 몇 배 차이 → 막힘 후류가 시간 해상도에 훨씬 민감
- 할 일: Δt 0.0005 계산 (0.001 채택 근거), 선배 표 6 형식으로 Δt별 시간평균 W, W RMS, ΔP, z = 160 좌우 편차, 체적평균 쿠란 수 정리. 측정 평면에 해당하는 단면의 공간평균 RMS도 뽑아 선배 값과 비교. 재시작 방식과 적응 구간 제외를 논문에 명시

## 10.6 대화 이어가기
- 2026-11-30 대화가 너무 길어져 새 대화로 옮기기로 함. 새 대화에서는 이 md부터 읽고 시작

## 11. 남은 일 (2026-11-30 기준, 우선순위 순)

완료된 것: 케이스 설정 확인(11-29), RSM 필드 확인, SST 기존 cdat 와점성비(순간값만) 확인, Δt 0.002 완료 및 비교, Coarse 막힘 완료 및 비교, 막힘 없음 Realizable k-ε EWT 완료(막힘 효과 +6.82%, +2.93%), 4개 막힘 케이스 채널 11~33 평균 질량유량 비교(`channel_massflow_4cases.csv`)

1. **Fine 막힘 (워크스테이션 Y:\LIMJIHWAN\finecase_3mm_blockage)**: 12월 2일쯤 완료 예상. 끝나면 cas/cdat 내보내서 `check4.cse`와 같은 정의로 섹터 편차 비교. Coarse, Medium, Fine 편차 경향 정리
2. **Δt 0.0005 (D:\Timestep_sensitivity\0.0005sec_blockage)**: 시작 전. 0.001 채택 근거(선배 논문 3.4절 방식). 시작 전에 Data Sampling 항목, Data File Quantities, report definition(채널별 유량 포함)을 사용자에게 목록으로 확인받을 것. 0.5 s 해에서 재시작, 적응 400 스텝 후 통계 초기화, 평균 2000 스텝
3. **보고서 v6**: Δt 0.002 결과(막힘 바로 아래 편차 유지, 하류 감소, RMS 감소), Coarse 결과, 같은 단면 와점성비 비교(SST 1~7 대 k-ε 23~120), k-ε 막힘 효과(+6.82%), 채널 11~33 개별 유량 편차(5.5절) 반영. 5쪽 유지
4. **막힘 없음 RSM**: 사용자가 돌리기로 결정 (8.6 절차). 약 5~6일
5. **SST 와점성비 시간평균**: 기존 격자와 미러 격자를 1.5 s에서 이어 0.3 s, fluid zone dataset에 Turbulent Viscosity Ratio Mean 추가
6. **채널별 평균 질량유량 (막힘 없음 대조 및 시간 이력)**: 4개 막힘 케이스 추출 완료(5.5절). 막힘 없음 SST/k-ε cdat에서도 동일 평가면 채널 11~33 유량 뽑아 재분배율(%) 계산, 이후 신규 계산에는 채널별 유량 report definition(시간 이력) 추가
7. **막힘 없음 SST 좌우 편차 대조**: 기존 막힘 없음 SST cdat로 같은 섹터 편차 (계산 추가 없이)
8. Coarse 벽전단: report가 정압으로 잘못 정의돼 있어 cdat의 Wall Shear.Trnavg(325.4 Pa)만 있음. report 기준 값이 필요하면 별도 계산
9. ANS 2027 summary 초안 (2027-01-15 마감)
