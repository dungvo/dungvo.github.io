# Customer Insight — Vision & Knowledge

2026-11-27 · Phân tích nền tảng từ cuộc trao đổi, không phải tài liệu nghiệp vụ đã được doanh nghiệp xác nhận. Không có kinh nghiệm vận hành trực tiếp; các ví dụ là giả lập.

## 1. Bản chất bảo hiểm nhân thọ

Bảo hiểm khác bán lẻ: nhu cầu có thể chưa được nhận thức rõ, giao dịch ít, vòng đời hàng chục năm, giá trị bảo vệ trước rủi ro tương lai. Người mua (PO), người được bảo hiểm (LA), người thụ hưởng (BEN) và đại lý có vai trò khác nhau. Sở hữu sản phẩm không chứng minh khách hàng yêu thích hoặc cần sản phẩm đó.

## 2. Agent-driven và Customer-driven

Đại lý có thể thúc đẩy giao dịch thông qua tư vấn, chuyên môn sản phẩm, hoa hồng và chỉ tiêu; nhu cầu thực của khách hàng vẫn có thể cùng tồn tại. Ví dụ giả lập: hai nhóm khách tương đồng, Agent A bán 80% sức khỏe và 20% tích lũy, Agent B bán 20% sức khỏe và 80% tích lũy. Model X-Sell có thể học hành vi bán của Agent thay vì nhu cầu. Selection bias, confounding và exposure bias: không mua có thể do chưa được giới thiệu. Không suy diễn quan hệ nhân quả từ tương quan.

## 3. Từ Data đến Intelligence

Data: đóng phí trễ ba lần. Information: có hai hợp đồng hiệu lực. Analytics: tần suất trễ tăng. Insight: dấu hiệu khó khăn duy trì nghĩa vụ, cần xác minh nguyên nhân. Intelligence: lựa chọn hỗ trợ phù hợp, đo kết quả và học lại. Dashboard nhiều biểu đồ hoặc AUC cao không đồng nghĩa với hiểu khách hàng. Phân biệt sự thật, giả thuyết và điều chưa biết.

## 4. Vì sao ngành bảo hiểm cần Customer Insight?

Càng phụ thuộc đại lý càng cần hiểu giới hạn dữ liệu, không chỉ bán thêm. Sáu mục tiêu: Customer Understanding (identity, PO/LA/BEN); Customer Protection (phạm vi bảo vệ); Retention (duy trì); Agent Intelligence (ảnh hưởng tư vấn); Customer Value (giá trị dài hạn); Engagement (quan hệ trực tiếp). Hỗ trợ đại lý phục vụ tốt hơn, không mặc định thay thế đại lý.

## 5. Bốn góc nhìn 360

Customer 360: danh tính, hợp đồng, hành vi, nhu cầu, trải nghiệm. Agent 360: hành vi bán, chăm sóc, chất lượng tư vấn. Protection 360: quyền lợi, phạm vi và khoảng trống tiềm năng. Relationship 360: PO, LA, BEN, Agent, hợp đồng và quan hệ gia đình đã xác minh. Số hợp đồng không đo được mức bảo vệ đầy đủ; cần quyền lợi, số tiền bảo hiểm, nghĩa vụ tài chính, người phụ thuộc và nhu cầu.

## 6. ML: dự báo không phải nhu cầu

X-Sell dự báo khả năng mua trong điều kiện lịch sử, không chứng minh nhu cầu. MA Recapture: giả định MA là maturity, dự báo tái đầu tư khoản đáo hạn, cần xác nhận định nghĩa nghiệp vụ. Churn: nguy cơ khách rời bỏ, không phải nguyên nhân. Lapse: nguy cơ hợp đồng mất hiệu lực, không phải không thích bảo hiểm. CLV: giá trị kinh tế dự kiến, không phải giá trị con người. Uplift: tác động tăng thêm của hành động, cần dữ liệu can thiệp và đối chứng. Ví dụ giả lập: A không tư vấn 75%, có tư vấn 80% (+5 điểm %); B 20% và 80% (+60 điểm %). Cùng propensity nhưng tác động khác nhau; vẫn phải kiểm tra phù hợp.

## 7. Agent Influence Intelligence

Cần customer features (age, tenure, history), agent features (specialization, sales mix), quan hệ customer-agent (duration, interactions), product exposure, response (quan tâm, từ chối, chủ động), treatment/control, post-sale (cancellation, complaint, persistency), nhu cầu được xác nhận. Phân tích sales mix theo agent trong cùng segment, thay đổi persistency khi agent nghỉ, chủ động mua hay được tiếp cận, bán nhiều nhưng hủy/khiếu nại cao, chất lượng danh mục. Kiểm soát khác biệt khách hàng, khu vực, thời điểm và sản phẩm.

## 8. Kiến trúc Customer Intelligence

Customer + Agent + Policy + Interaction signals → Unified Identity, Relationship Graph, Feature Store → Needs, Agent Influence, Protection Gap, Risk, Propensity/Uplift, Value → Decision Intelligence (evidence, eligibility, suitability, consent) → Protect, Retain, Grow → Measurement & Learning (customer outcomes, experiment, feedback). Không tối ưu doanh số đơn thuần; cân bằng kết quả khách hàng và doanh nghiệp.

## 9. Đánh giá nền tảng hiện tại

Identity, Overview và Lineage đúng hướng kỹ thuật; Customer 360 thiếu nhu cầu và quyền lợi; Relationship thiếu phân tích Agent; Segmentation thiên về hợp đồng; Feature Store thiếu Agent/Interaction; ML thiên về propensity; Next Best Action thiếu điều kiện quyết định. Agent Intelligence, Protection Intelligence và Customer Needs Intelligence chưa có. Nền tảng hiện tại là prototype, không phải nền tảng hoàn chỉnh.

## Nguyên tắc phát triển

- Đọc tài liệu này trước khi sửa Customer Insight; kiểm tra yêu cầu mới có phù hợp mục tiêu Protect, Retain, Grow và kết quả khách hàng.
- Phân biệt dữ liệu quan sát, suy luận, giả thuyết và dữ liệu chưa có; không biến score thành nhu cầu hoặc quyết định tự động.
- Không suy diễn quan hệ gia đình từ hợp đồng chung; phân biệt grain customer, policy, agent và role.
- Không dùng dữ liệu thật, tên hoặc hình ảnh nội bộ trên GitHub công khai. Chỉ dùng dữ liệu giả lập/ẩn danh phù hợp.
- Mỗi feature/model cần định nghĩa, grain, snapshot, lineage, giới hạn và bằng chứng; kiểm tra leakage và point-in-time.
- Giữ graph Customer 360 dạng 2D sáng, Relationship Explorer có 3D tùy chọn; ưu tiên responsive, dễ đọc và QA thực tế.
- Không tuyên bố model đã train, causal impact, deployment hoặc QA nếu chưa xác minh. MA là thuật ngữ cần xác nhận.

## Ba câu hỏi định hướng

- Hiểu khách hàng hay chỉ hiểu hợp đồng đã bán?
- Dự báo nhu cầu hay khả năng đại lý bán được sản phẩm?
- Tối ưu doanh số ngắn hạn hay giá trị quan hệ 10–20 năm?


## 10. Tính khả thi dữ liệu bảo hiểm

| Bài toán | Có thể quan sát nếu đủ nguồn | Cần bổ sung | Không được kết luận |
| --- | --- | --- | --- |
| Agent Intelligence | Customer/Agent counts, sales mix, ANP, persistency | CRM, agent history, survey for interactions/NPS | Không gán % ảnh hưởng nhân quả từ sales |
| Protection Intelligence | Benefit/Rider, sum assured, expiry nếu có chi tiết quyền lợi | FNA, thu nhập, nghĩa vụ, người phụ thuộc, bảo hiểm ngoài công ty | Không chấm % đủ bảo vệ nếu chưa có nhu cầu mục tiêu |
| Customer Needs | Policy, payment, claim, cancellation: hành vi quan sát | CRM, exposure, response, FNA, survey, direct interaction | Không biến lịch sử mua hoặc score thành nhu cầu |
| Predictive & Decision | Lapse, churn, MA Recapture, X-Sell nếu có lịch sử và nhãn phù hợp | Eligibility, suitability, consent; treatment/control và outcome cho uplift | Không xem propensity là nhu cầu hoặc causal impact |

Ví dụ giả lập: Agent A có 80% hợp đồng bảo vệ, B có 20%, C có 35%, toàn công ty 45%. Đây là sales mix, không phải tỷ lệ ảnh hưởng của đại lý. So sánh cần kiểm soát phân khúc, thời điểm, khu vực, sản phẩm và cỡ mẫu. Protection Portfolio có thể hiển thị quyền lợi thực tế, nhưng chưa kết luận đủ/thiếu nếu thiếu FNA. Không mua có thể vì chưa được giới thiệu. Nhiều record giao dịch không đồng nghĩa hiểu động cơ mua.

### Data Readiness

1. Transaction: Client, Policy, Payment, Agent
2. Behavioral: History, Claim, Service
3. Predictive: Feature, lịch sử, nhãn và kiểm định
4. Needs: FNA, CRM, Survey, Direct Interaction
5. Decision: Suitability, Consent, Experiment, Uplift

Ưu tiên identity, 360, relationship, segmentation, payment behavior, agent mix, persistency; maturity nếu có ngày đáo hạn; coverage nếu có benefit; ML nếu đủ lịch sử và nhãn. Needs, protection gap và uplift phụ thuộc dữ liệu bổ sung.

## 11. Quyết định thiết kế đã thống nhất

| Module hiện có | Hướng tích hợp đề xuất |
| --- | --- |
| Overview | Identity flow, portfolio; thêm tóm tắt data readiness |
| Customer 360 | Giữ graph 2D, hành trình, phí; gom Protection Portfolio, Needs & Evidence, Agent context vào tab hiện có hoặc tab con |
| Segmentation | Thêm phân khúc theo payment, persistency, agent/product mix; so sánh nhóm tương đồng |
| Relationship Explorer | Giữ 3D/2D; thêm góc nhìn Agent và quan hệ đã xác minh |
| Feature Store / ML / Lineage | Mở rộng feature, model, nguồn, grain, snapshot, nhãn và giới hạn; giữ module kỹ thuật |
| Action Intelligence | Gom suitability, consent, evidence, hỗ trợ duy trì, experiment và uplift |
| Data Workspace | Gom kiểm kê nguồn, chất lượng, lịch sử, nhãn và Data Readiness Explorer |
| Business Cases / Vision | Danh mục bài toán và kiến thức; liên kết module hiện có, không nhân bản dashboard |

- Evolution, không Rewrite: giữ code, chart, dữ liệu, layout và tính năng đang hoạt động; không thay đổi lớn nếu chưa duyệt mockup.
- Ưu tiên gom nội dung vào module/tab hiện có; chỉ thêm tab con khi có câu hỏi nghiệp vụ riêng; menu mới là ngoại lệ cần thống nhất.
- Mockup là tham chiếu visual, không phải bằng chứng dữ liệu. Không hiển thị số giả lập như KPI thực tế.
- Data readiness là điều kiện cần, không đủ: kiểm tra coverage, chất lượng, lịch sử, grain, nhãn, point-in-time và thiết kế nhân quả.
- Chưa kiểm kê schema thực tế; chỉ yêu cầu tên nhóm bảng và ý nghĩa, không yêu cầu record thật.
- Không đưa roadmap theo số phiên bản lên Vision & Knowledge.


## 12. Agent Insight theo Business Context và thời điểm (2026-12-12)
Cùng agent, khách hàng, sản phẩm nhưng khác chỉ tiêu, hoa hồng, thưởng, chiến dịch, thời hạn, tiến độ cá nhân thì lựa chọn có thể thay đổi. Business Context bao quanh Customer, Agent, Product Insight; không nhất thiết là menu riêng. Phase 1 vẫn tập trung Customer Insight.

Ví dụ giả lập: A gồm ba khách, mỗi người 20 triệu APE, dễ tiếp cận hơn nhưng dự kiến duy trì thấp; B gồm một khách 60 triệu APE, khó tiếp cận hơn nhưng dự kiến duy trì cao. Giả định phí năm bằng APE trong ví dụ, không phải quy tắc chung.
| Chính sách giả lập | A | B |
|---|---:|---:|
| 2 triệu/khách mới | 6tr | 2tr |
| 10% tổng APE | 6tr | 6tr |
| 8tr nếu một hợp đồng APE ≥ 50tr | 0 | 8tr |
| 10% APE còn hiệu lực (giả định A 50%, B 100%) | 3tr | 6tr |

Mức thưởng tiềm năng nếu đủ điều kiện, không phải giá trị kỳ vọng. Xét xác suất thành công, công sức, deadline và chỉ tiêu còn thiếu. Nếu sản phẩm yêu cầu phí năm ≥50tr, ba khách có ngân sách 20tr không phù hợp; không ép mua. Suitability, affordability, consent và quyền lợi khách hàng là ràng buộc trước tối ưu thưởng. Không suy diễn động cơ cá nhân từ dữ liệu bán.
Dữ liệu: incentive version/effective dates, target type/threshold, product eligibility, agent progress as-of, campaign, assignment, exposure/response, suitability, issue, persistency, complaints. Point-in-time join, tránh leakage từ thưởng thực nhận tương lai; kiểm tra drift, confounding, selection/exposure bias; so sánh cohort hoặc thí nghiệm phù hợp.
Nguồn: [IAIS – Issues Paper on customers receiving value from insurance products (11/2026)](https://www.iais.org/2026/11/iais-publishes-issues-paper-on-customers-receiving-value-from-insurance-products/); [IAIS – Fair treatment (2025)](https://www.iais.org/2025/07/iais-publishes-application-paper-on-fair-treatment-of-a-wide-range-of-consumers/). Các vấn đề hoa hồng/xung đột lợi ích được thảo luận trong ngành, không chứng minh chính sách cụ thể.

## 13. Cơ sở của Closed-loop Customer Intelligence Framework
Data → Insight → Action → Result/Feedback → Data là mô hình đề xuất cho dự án, không phải tên một tiêu chuẩn quốc tế đã xác minh. Ghi Decision trên cạnh Insight → Action. Cơ sở tương đồng chức năng:
- [PDSA – Deming Institute](https://deming.org/explore/pdsa/): Plan, Do, Study, Act, cải tiến liên tục; [AHRQ](https://www.ahrq.gov/cahps/improvement-guide/improvement-models/plan-do-study-act.html) minh họa trong y tế.
- [OODA – Canada National Defence](https://www.canada.ca/en/department-national-defence/maple-leaf/defence/2023/11/ooda-loop-halfbeat.html): John Boyd, Observe, Orient, Decide, Act, quân sự; phản hồi cập nhật quan sát.
- [CRISP-DM – IBM](https://www.ibm.com/docs/en/spss-modeler/18.6.0?topic=projects-crisp-dm-view): business understanding, data understanding, preparation, modeling, evaluation, deployment, phương pháp data mining liên ngành. Không thay thế đo lường outcome vận hành.
- [Microsoft Dynamics 365](https://learn.microsoft.com/en-us/dynamics365/customer-insights/data/real-time-web-personalization-scenarios): ví dụ khép vòng phân khúc/hành động/phản hồi web.
Không gọi các bước tương đương hoàn toàn hoặc gán mô hình dự án cho các tác giả trên.

| Cạnh | Vai trò đề xuất | Việc làm |
|---|---|---|
| Data → Insight | DE + DS + SME | Data quality, phân tích, kiểm chứng |
| Insight → Action | Business + DS + Compliance | Quyết định, suitability, consent, owner và KPI |
| Action → Result | Agent + Ops + CRM | Thực thi, ghi exposure, phản hồi, từ chối và outcome |
| Result → Data | BI + DE + DS | Đối chứng, đo tác động, ingest, theo dõi drift, học lại |

## 14. Điều kiện tạo giá trị và điểm nghẽn
Business/People định hướng câu hỏi và quyết định; Data làm nền bằng chứng; Model khuếch đại phân tích (rule hoặc thống kê đơn giản có thể đủ); Tools/Workflow đưa insight đến người thực hiện; Action/Feedback chứng minh tác động. Không có tỷ trọng chung. Nút thắt phụ thuộc độ trưởng thành, không mặc định model quan trọng nhất.
Bảo hiểm có nhu cầu tiềm ẩn, dữ liệu giao dịch thưa, kết quả dài hạn, vai trò PO/LA/BEN, agent và thưởng gây bias, sản phẩm phức tạp, dữ liệu nhạy cảm và drift. Cần FNA, quyền lợi, affordability, consent, identity/role/time, interaction/exposure, outcome, kiểm chứng và giám sát.
Ví dụ: đóng phí trễ 3 lần → giả thuyết quên/lỗi thanh toán/khó khăn tài chính → xác minh nguyên nhân → hỗ trợ phù hợp → đo persistency, complaint, đối chứng → phản hồi vào dữ liệu. Insight không phải nguyên nhân đã biết; Intelligence là hành động và học có kiểm chứng.
Ưu tiên pilot retention/service: mục tiêu, owner, KPI → kiểm tra dữ liệu tối thiểu → insight có căn cứ → workflow nhỏ → thử nghiệm và đo → mở rộng. Ví dụ giả lập 1.000 khách mỗi nhóm, retention 90% đối chứng và 93% can thiệp, +3 điểm % và 30 khách tăng thêm theo ước lượng điểm; cần đánh giá độ bất định, chi phí, khiếu nại. Không phải kết quả thực.
Đọc các hình minh họa và bài tập mở đáp án trong [Vision & Knowledge](vision.html#context-insight).


## 15. Research, Evidence & Industry Practices (2026-12-12)

Evidence supports components of the proposed framework, not the entire framework as a verified causal solution. Read the illustrated source cards, method, result, application, limitation and validation playbook in [Vision & Knowledge chapter 15](vision.html#research-evidence).

| Source | Evidence type | What it supports | Limit |
|---|---|---|---|
| [Anagol, Cole & Sarkar (2017), Review of Economics and Statistics](https://www.hks.harvard.edu/centers/cid/publications/understanding-advice-commissions-motivated-agents-evidence-indian-life); [J-PAL fieldwork](https://www.povertyactionlab.org/evaluation/bad-advice-explaining-persistence-whole-life-insurance-india) | Field experiments, India life insurance | Commission disclosure affected product recommendations; product knowledge also matters | Not every agent or market |
| [Eling & Kiesenbauer (2014), Journal of Risk and Insurance](https://doi.org/10.1111/j.1539-6975.2012.01504.x) | >1m contracts, German insurer, statistical models | Customer/product characteristics and contract age associated with lapse | Association, not intervention |
| [Guelman et al. (2015), Uplift Random Forests](https://doi.org/10.1080/01969722.2015.1012892); [2014 personalized treatment](https://www.sciencedirect.com/science/article/pii/S0167668714000717) | Methods and empirical insurance applications | Incremental treatment effect and targeted retention/cross-sell | Must validate action and market |
| [SOA & LIMRA (2024), Term/Whole Life Lapse/Surrender](https://www.soa.org/resources/experience-studies/2024/15-22-twlls/) | 28 companies, anniversaries 2015–2022 | Persistency benchmarking by product/cohort | US benchmark not local target |
| [Capgemini World Life Insurance Report 2025](https://www.capgemini.com/gb-en/insights/research-library/world-life-insurance-report-2025/) | 6,186 customers, 18 countries; 213 executives, 16 markets | 52% report legacy technology obstacle; best-in-class NPS 38% higher, expense ratio 11% lower vs mainstream | Survey/benchmark, not causal attribution |
| [AIA Forrester award (2025)](https://www.forrester.com/blogs/aia-wins-forrester-award-in-apac/); [Human8 AIA360](https://www.wearehuman8.com/cases/how-an-ongoing-community-provides-a-holistic-customer-view/) | Named implementation cases | 905,000 feedback responses, 15 markets in 2024; 48-hour closed-loop; AIA360 community of 3,000 customers | Award and partner reports, no public control group |
| [FWD Smart Insurance Framework, Celent](https://www.celent.com/en/insights/798644064) | Named case, public summary | AI Customer 360, Next Best Offer, Lapse Prevention; Group Data/country collaboration | Full case and causal results not verified |
| [IAIS (2025), Fair treatment of a wide range of consumers / ICP 19](https://www.iais.org/2025/07/iais-publishes-application-paper-on-fair-treatment-of-a-wide-range-of-consumers/) | Supervisory guidance | Fair treatment throughout product lifecycle | Not ROI or local legal determination |

Validation: define a testable retention/service hypothesis, owner, outcome and guardrails. Validate identity/grain/eligibility/snapshot and labels; compare rules vs models on time-held-out data and calibrate; validate with SME. Randomize eligible consenting customers to usual care vs rule-based vs insight-guided treatment when feasible, same resources; cluster if agent contamination likely. Never withhold required service. Predefine duration, sample size, analysis and guardrails. Estimate incremental intent-to-treat outcomes with uncertainty, cost and complaints; log exposure and feedback; scale only if evidence supports customer and business benefit. Example (synthetic): 90% vs 93% retention, 1,000 per arm, +3 percentage points, estimated 30 incremental retained customers, not an actual result.


## 16. Đọc sâu nghiên cứu và cách thuyết trình (2026-12-12)
Xem [bản đọc trực tiếp trên web, chương 16](vision.html#research-reading) với 10 ghi chú nghiên cứu: mức truy cập, kết quả, giới hạn, ứng dụng, câu nói thuyết trình, link chính và tài liệu bổ sung.
- [Anagol et al. working paper](https://www.hbs.edu/ris/Publication%20Files/12-055_13c23c02-e57f-4aea-9630-316aa4b772ce.pdf), section 6.2, tables 1/6: 1,031 lượt mystery-shopper audit qua ba thí nghiệm; sau quy định công khai hoa hồng ULIP, ước lượng khuyến nghị giảm 17 điểm % có kiểm soát. So sánh trước/sau có khác biệt thành phần, không suy rộng cho từng agent hoặc doanh số.
- [Eling & Kiesenbauer](https://doi.org/10.1111/j.1539-6975.2012.01504.x): abstract; product and policyholder characteristics linked to lapse; duration-aware features, no causal claim.
- [Guelman uplift](https://doi.org/10.1080/01969722.2015.1012892): abstract; applied insurer retention case, compare treatments; full text inaccessible. [Personalized treatment](https://www.sciencedirect.com/science/article/pii/S0167668714000717).
- [SOA & LIMRA public PDF](https://www.soa.org/globalassets/assets/files/resources/experience-studies/2024/15-22-twlls.pdf), pp. 1–3: 135.9m policy exposures, 5.4m lapse/surrender events; level-term lapse rises before end of level period; factors can reverse with duration. Exposure is not unique customers; US scope, not local benchmark.
- [McKinsey Asian personalization](https://www.mckinsey.com/industries/financial-services/our-insights/how-personalization-at-scale-can-invigorate-asian-insurers): 5-level maturity from mass through segmentation to individual real-time personalization; intermediary/channel fragmentation; not a formal standard.
- [McKinsey insurance CX](https://www.mckinsey.com/industries/financial-services/our-insights/insurance/elevating-customer-experience-a-win-win-for-insurers-and-customers): >8,500 surveyed, 40 North American insurers, 9 journeys, 40+ subjourneys; observational benchmark. [Capgemini report 2025](https://www.capgemini.com/insights/research-library/world-life-insurance-report-2025/) published October 2024: 52% legacy obstacle, 38% higher NPS and 11% lower expense ratio in best-in-class group, not causal.
- [AIA Forrester](https://www.forrester.com/blogs/aia-wins-forrester-award-in-apac/): 905k feedback/15 markets in 2024, 48-hour closed-loop, cross-functional ownership; case report without public control.
- [FWD Celent](https://www.celent.com/en/insights/798644064): public search summary only, C360/NBO/lapse prevention, no verified ROI.
- [LIMRA Barometer 2026](https://www.limra.com/barometer): research program overview, self-reported US consumer need and behavior; not full report.
- [IAIS AI supervision](https://www.iais.org/2025/07/the-iais-publishes-application-paper-on-the-supervision-of-artificial-intelligence/), [fair treatment webinar and slides](https://www.iais.org/events/public-discussion-session-on-application-paper-on-fair-treatment-of-a-wide-range-of-consumers/): risk-based governance, accountability, robustness, explainability, fairness and redress; not a local legal determination.
Presentation: A/B exercise → incentive context → insurance insight → AIA closed-loop and uplift → local pilot. External evidence supports hypotheses and design, not local ROI. Full text availability is stated per source; no proprietary material copied. Keep all company-specific data private.


## 17–18. Customer Insight knowledge sharing & speaker practice (2026-12-12)
- [Chapter 17 — 20 slides, screen keywords, Vietnamese speaker notes and demo cues](vision.html#presentation-master). Approx. 34 minutes, excluding Q&A; synthetic data and prototype status. A/B exercise → insurance context → insight/intelligence → live demo → value/closing.
- [Chapter 18 — 71 questions and answers linked to all 20 slides](vision.html#presentation-qa). Study by definition, example, limitation and validation. Covers Business, agent incentives, identity/roles, data/architecture, graph, segmentation, ML, uplift, governance, ROI and pilot.
- Answer in your own words first, then reveal answers. External references support hypotheses, not local ROI. No proprietary company data.


## 19. Knowledge Sharing synthesis
- [Ordered slide gallery](presentation-gallery.html), [interactive English study preview](presentation-preview.html), [speaker script](vision.html#presentation-master), [71 Q&A](vision.html#presentation-qa), [research notes](vision.html#research-reading), [synthesis](vision.html#sharing-synthesis).
- Presentation: one message per slide; approved premium ivory/navy/teal/gold style; evidence supports story, demo is central; Vietnamese meaning/intent/vocabulary separate. Gallery uses actual WebP image assets when published, clearly labeled HTML/SVG fallback otherwise. New image designs exist for 01, 08–14, 17, 20; remaining 10 prior draft designs. Slide 13 mockup must not present research numbers as prototype KPIs.
- Relationship Intelligence: overview → cluster → focus → action; 3D optional, choose 2D/table when clearer. Edge role, provenance, time and evidence required. Agent departure example identifies servicing gaps, not causal lapse. References: [Shneiderman 1996](https://doi.org/10.1109/VL.1996.545307), [Zurich / Neo4j vendor case](https://neo4j.com/customer-stories/zurich-insurance/). Proposed action prioritization is not an implemented feature.
- External evidence supports hypotheses; validate with local controlled pilot. Keep public repo synthetic and company context private.
