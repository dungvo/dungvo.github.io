# Beyond Customer Insight: Customer, Agent và Product Insight trong bảo hiểm nhân thọ

**AI Studio · Insurance & Business · 31/12/2026**

Chủ đề: Insurance Intelligence, Customer 360, Agent 360, Product 360, Distribution Analytics, Persistency, Semantic Layer.

> Hiểu khách hàng là cần thiết, nhưng để quyết định phục vụ ai, thông qua ai, bằng sản phẩm nào và với kết quả dài hạn ra sao, doanh nghiệp cần kết nối cả khách hàng, phân phối và sản phẩm.

## 1. Vấn đề và nguyên lý

Customer Insight giúp trả lời khách hàng là ai, có nhu cầu gì, đang ở giai đoạn nào và có tín hiệu rời bỏ hay không. Trong bảo hiểm nhân thọ, việc ký hợp đồng mới chỉ là khởi đầu của một cam kết có thể kéo dài nhiều năm. Chất lượng tư vấn, khả năng tiếp tục đóng phí, quyền lợi, dịch vụ và trải nghiệm bồi thường đều góp phần tạo nên kết quả.

Agent ở đây là đại lý/tư vấn viên bảo hiểm (không phải AI agent). Trong bancassurance, môi giới và kênh trực tiếp, đối tượng phân tích tương ứng có thể là người tư vấn, đối tác, điểm bán, kênh hoặc hành trình số. Không phải mọi hợp đồng đều có đại lý cá nhân.

| Trụ cột | Câu hỏi | Quyết định có thể hỗ trợ |
| --- | --- | --- |
| Customer Insight | Phục vụ ai, nhu cầu và rủi ro là gì? | Segmentation, retention, protection gap |
| Agent Insight | Ai tư vấn hoặc phục vụ, chất lượng và năng lực ra sao? | Coaching, phân bổ lead, chuyển giao khách hàng, agent retention |
| Product Insight | Đề xuất giải pháp nào, có phù hợp và bền vững không? | Product suitability, thiết kế, định giá, quản trị danh mục |
| Insurance Intelligence | Kết hợp ba góc nhìn để làm gì? | Next Best Action, tăng trưởng có chất lượng, bảo vệ khách hàng |

Đây là khung phân tích đề xuất, không phải mô hình bắt buộc của ngành. Customer centricity vẫn là mục tiêu; Agent và Product là những chiều bổ sung giúp hiện thực hóa mục tiêu đó.

## 2. So sánh với các ngành khác

| Ngành / mô hình | Customer Insight | Product Insight | Sales / Agent Insight | Quan hệ và KPI ví dụ |
| --- | --- | --- | --- | --- |
| Bán lẻ đại chúng (Retail) | Sở thích, giỏ hàng, tần suất mua | Chủng loại, giá, tồn kho, biên lợi nhuận | Cửa hàng, nhân viên, hiệu quả phục vụ | Giao dịch lặp lại; revenue, basket size, repeat purchase |
| E-commerce | Hành trình click, tìm kiếm, chuyển đổi | Catalog, recommendation, giá, giao hàng | Kênh truyền thông, funnel, seller hoặc marketplace | Tương tác số dày; conversion, GMV, return rate |
| Ngân hàng bán lẻ | Nhu cầu tài chính, lịch sử giao dịch | Lãi suất, phí, rủi ro tín dụng | Chi nhánh, RM, digital channel | Giao dịch thường xuyên; CASA, NIM, NPL |
| Viễn thông | Mức sử dụng, churn, nhu cầu kết nối | Gói cước, vùng phủ, chất lượng dịch vụ | Kênh bán, chăm sóc, đối tác | Thuê bao; ARPU, churn, service quality |
| Bất động sản | Nhu cầu, khả năng chi trả | Đặc điểm, pháp lý, vị trí | Môi giới, chất lượng tư vấn | Giao dịch ít và giá trị cao; conversion, thời gian chốt |
| Wealth Management | Mục tiêu, khẩu vị rủi ro | Danh mục, chi phí, risk/return | Financial adviser, RM | Quan hệ tư vấn dài hạn; AUM, retention, suitability |
| Bảo hiểm nhân thọ qua đại lý | Nhu cầu bảo vệ, vòng đời, khả năng duy trì phí | Quyền lợi, loại trừ, thời hạn, phí, rủi ro, giá trị | Tư vấn ban đầu và có thể phục vụ sau bán | Hợp đồng dài hạn; APE, VNB, persistency, claim experience |

Bảng là so sánh định tính theo mô hình phổ biến, không phải số liệu khảo sát hay xếp hạng ngành. Không gán điểm 1–5 như thể đo lường được. Retail chuyên biệt, private banking, bất động sản và wealth management cũng có thể phụ thuộc mạnh vào người tư vấn; bảo hiểm đơn giản bán trực tiếp có thể ít phụ thuộc vào đại lý.

### Dẫn chứng về sự khác biệt

- McKinsey (2022) [1] phân tích rằng doanh nghiệp bảo hiểm thường có ít điểm tiếp xúc trực tiếp hơn bán lẻ, hàng tiêu dùng và truyền thông. Do đó, cần phát triển cá nhân hóa qua các điểm tiếp xúc và công cụ hỗ trợ tư vấn, thay vì sao chép nguyên xi mô hình e-commerce.
- Khảo sát Bắc Mỹ năm 2023 của McKinsey [2] trên hơn 8.500 khách hàng bảo hiểm (nhân thọ và P&C) mô tả khách hàng thường tương tác với nhà bảo hiểm 1–2 lần/năm, trong khi ngân hàng có tần suất cao hơn khoảng 10–20 lần. Đây là nhận định trong phạm vi nghiên cứu, không phải định luật của mọi thị trường.

### Khác biệt về trọng tâm mô hình dữ liệu

```mermaid
flowchart LR
  subgraph Retail["Retail / E-commerce — mô hình giản lược"]
    C1[Customer] --> T[Transaction / Order]
    P1[Product / SKU] --> T
    S1[Channel / Store] --> T
  end
  subgraph Insurance["Life Insurance — mô hình giản lược"]
    C2[Party / Customer] --> R[Policy & Roles]
    A[Agent / Distribution] --> R
    P2[Product Version & Coverage] --> R
    R --> E[Premium / Claim / Service Events]
  end
```

Retail và e-commerce vẫn có quan hệ dài hạn, subscriptions và dịch vụ sau bán. Sơ đồ chỉ minh họa vì sao hợp đồng, vai trò các bên và lịch sử hiệu lực cần được đặt ở trung tâm phân tích bảo hiểm.

## 3. Agent Insight: dẫn chứng và dữ liệu cần xây dựng

| Bằng chứng | Kết quả hoặc quan sát | Ý nghĩa và giới hạn |
| --- | --- | --- |
| LIMRA/LOMA conference (2024), slide 10 [3] | Khoảng 90% phí trong thống kê phân phối được ghi nhận qua nhóm tư vấn viên; năm 2022 gồm 39% affiliated và 50% independent. | Kênh tư vấn vẫn có vai trò lớn trong thị trường được trình bày; không suy rộng thành tỷ lệ Việt Nam. |
| Cùng slide [3], Insurance Barometer Study 2023 | Trong nhóm 43% khách hàng đã thử mua bảo hiểm nhân thọ online, 75% đã trao đổi với chuyên gia tài chính hoặc đại lý ở một bước nào đó. | Online và tư vấn có thể bổ trợ nhau; mẫu số không phải toàn bộ khách hàng. |
| McKinsey (2023), khảo sát Bắc Mỹ [2] | 20% người được khảo sát cho biết có khả năng đổi nhà bảo hiểm nếu tư vấn viên của họ rời đi. | Ý định tự báo cáo, không phải tỷ lệ churn thực tế hay tác động nhân quả. |
| McKinsey (2023), AI-ready agency [4] | Một case sử dụng dữ liệu địa lý cho tuyển dụng, tín hiệu hành vi cho đề xuất hành động và hiệu suất cá nhân cho đào tạo; thời gian đạt năng suất rút ngắn, retention cải thiện. | Cơ hội phân tích vòng đời agent; kết quả của case cụ thể. |
| McKinsey (2026) [5] | Ước tính khoảng 95% phí nhân thọ tại Mỹ được phân phối qua đại lý, broker và các trung gian được nghiên cứu. | Không cộng hoặc so sánh trực tiếp với tỷ lệ LIMRA do khác thời kỳ, phạm vi và định nghĩa. |

**Agent 360** có thể gồm hồ sơ, trạng thái hoạt động, thời gian làm việc, chứng chỉ/phạm vi tư vấn, cấp bậc, đơn vị và vùng; lead và conversion; lịch sử đào tạo; danh mục hợp đồng theo vai trò; APE, VNB, persistency, khiếu nại, chất lượng phục vụ, lịch sử tương tác. Cần xác định người bán ban đầu khác người phục vụ hiện tại, và phân biệt KPI của cá nhân với KPI cấp team.

Agent Productivity không đơn thuần là bán nhiều. Duy trì hợp đồng, tư vấn phù hợp, khiếu nại, chất lượng chăm sóc và tuân thủ nên là guardrails. Không kết luận một agent yếu chỉ từ tỷ lệ lapse thô khi họ phục vụ các nhóm khách hàng, sản phẩm hoặc khu vực khác nhau.

## 4. Product Insight: dẫn chứng và dữ liệu cần xây dựng

- Khảo sát của McKinsey [2] cho thấy khoảng 40% **trong nhóm đang cân nhắc hủy hợp đồng** cho rằng họ không cần sản phẩm nữa hoặc không thấy đủ giá trị. Đây không phải tỷ lệ của toàn bộ khách hàng và không chứng minh sản phẩm là nguyên nhân duy nhất.
- EIOPA, Insurance Distribution Directive (IDD), Article 25 [6], quy định tại EU việc xác định thị trường mục tiêu, đánh giá rủi ro của sản phẩm đối với thị trường đó, lựa chọn chiến lược phân phối phù hợp, theo dõi sản phẩm trong vòng đời. Đây là bằng chứng về tầm quan trọng của product governance và customer suitability, không phải quy định pháp luật trực tiếp áp dụng tại Việt Nam, cũng không yêu cầu một hệ thống kỹ thuật tên Product 360.

**Product 360** có thể gồm mã sản phẩm và phiên bản theo thời gian, main plan/rider, quyền lợi và loại trừ, thời hạn, cấu trúc phí và phương thức đóng, phân khúc mục tiêu, điều kiện đủ/không đủ, kênh được phép phân phối; APE, VNB, persistency, lapse/surrender, claim ratio theo định nghĩa được duyệt, profitability và complaint theo cohort.

Cần phân biệt product catalog (mô tả) với product performance (đo kết quả) và product suitability (đánh giá phù hợp). Không dùng xác suất mua hoặc lợi nhuận làm tiêu chí duy nhất để recommend sản phẩm.

## 5. Persistency: vì sao phải phân tích kết hợp?

SOA và LIMRA/LL Global, nghiên cứu Guaranteed Issue and Simplified Issue Life Persistency Study (2013) [7], trang in 18 (PDF 19), nhóm Guaranteed Issue:

| Cơ sở đo | Independent channel | Direct marketing |
| --- | ---: | ---: |
| Lapse theo số hợp đồng | 6,6% | 9,1% |
| Lapse theo số tiền bảo hiểm (face amount) | 10,9% | 9,5% |

Thứ tự đảo chiều khi thay đổi cơ sở đo. Mẫu hợp đồng khai thác qua independent chỉ chiếm khoảng 8% exposure về số hợp đồng và có số tiền bảo hiểm bình quân lớn hơn. Báo cáo cũng nêu sự khác biệt về mức bảo hiểm, kênh và thiết kế sản phẩm. Không thể kết luận direct marketing hay independent agent luôn tốt hơn.

Nghiên cứu SOA/LL Global năm 2018 về Flexible Premium Universal Life Products trong giai đoạn 2009–2013 [8], trang 39, hình 44–45, cho thấy kênh có tỷ lệ lapse/surrender cao nhất khác nhau giữa nhóm accumulation và secondary guarantee. Kết quả dựa trên sáu công ty cung cấp dữ liệu về kênh, không đại diện tự động cho mọi sản phẩm hoặc doanh nghiệp.

**Ví dụ giả định:** Một nhóm hợp đồng có persistency tháng 13 thấp. Customer Insight tìm tín hiệu thu nhập/khả năng chi trả và lịch sử thanh toán. Agent Insight kiểm tra chuyển giao người chăm sóc, chất lượng tư vấn, hoạt động follow-up. Product Insight kiểm tra phí, quyền lợi, cách thiết kế và mức độ phù hợp. Claim và service events có thể bổ sung lý do. Chưa kết luận nguyên nhân nếu chưa kiểm chứng bằng dữ liệu và phản hồi khách hàng.

Nên phân tích cohort theo tháng phát hành, policy duration, product version, loại hợp đồng, phân khúc, kênh và giai đoạn agent. So sánh các nhóm có điều kiện tương đồng; chú ý selection bias, survivorship bias, dữ liệu đến muộn, missing agent assignment và confounding. Dữ liệu tương quan chỉ giúp tạo giả thuyết; thử nghiệm hoặc thiết kế đánh giá phù hợp mới giúp ước lượng tác động của hành động.

## 6. Business Value khi kết nối ba trụ cột

| Kết hợp | Use case | Hành động | KPI / guardrail |
| --- | --- | --- | --- |
| Customer + Product | Next Best Product | Đề xuất giải pháp đáp ứng nhu cầu bảo vệ thực tế | Conversion, suitability, complaints |
| Customer + Agent | Next Best Agent / service routing | Chuyển giao chăm sóc phù hợp năng lực và ngôn ngữ | SLA, retention, quality |
| Agent + Product | Agent Enablement | Coaching theo thiếu hụt kiến thức, không chỉ sales ranking | Training completion, persistency |
| Customer + Agent + Product | Next Best Action | Nhắc phí, giải thích quyền lợi, hỗ trợ khách gặp khó khăn hoặc đề xuất tư vấn khi phù hợp | Incremental retention, VNB, customer outcomes |

McKinsey (2021) [9] mô tả một pilot ở doanh nghiệp đa dòng sản phẩm kết hợp phân tích khách hàng, coaching và công cụ hỗ trợ đại lý; cross-selling nhân thọ, sức khỏe, hưu trí/annuity tăng gross written premiums khoảng 50%. Một ví dụ propensity model dùng khoảng 200 điểm dữ liệu thuộc bốn nhóm: agent, policy, claim/tương tác và customer. Đây là case study tư vấn, không phải bằng chứng rằng riêng dữ liệu agent tạo ra mức tăng đó hay mức tăng có thể tái lập ở mọi công ty.

### Metric governance

| Metric | Đo lường gì / ví dụ grain | Điều kiện cần thống nhất |
| --- | --- | --- |
| APE (Annual Premium Equivalent) | Quy mô khai thác mới; hợp đồng hoặc coverage đủ điều kiện | Phí định kỳ quy năm + tỷ lệ phí đơn (thường 10%, cần xác nhận), ngày ghi nhận, loại phí và điều chỉnh; không phải doanh thu kế toán |
| VNB (Value of New Business) | Giá trị kinh tế của khai thác mới; cohort/sản phẩm | Phương pháp actuarial, assumptions, phiên bản tính; không phải tiền phí |
| Persistency M13/M25 | Tỷ lệ duy trì hợp đồng hoặc phí tại mốc thời gian tương ứng | Cohort, mẫu số đủ điều kiện, số hợp đồng hay phí, trạng thái, grace period |
| Lapse / surrender | Mất hiệu lực hoặc chấm dứt theo định nghĩa | Phân biệt sự kiện, thời điểm và cơ sở đo; không mặc định là 1 - persistency trong mọi cách tính |
| Customer retention / CLV | Giữ quan hệ, giá trị dài hạn cấp customer | Vai trò customer, horizon, discount/cost, chính sách và giả định |
| Agent productivity / conversion | Kết quả khai thác hoặc chuyển đổi trên đơn vị agent / lead | Định nghĩa active agent, stage, credit allocation, cửa sổ quan sát |
| Product profitability / claim ratio | Hiệu quả kinh tế và bồi thường theo version/cohort | Phương pháp actuarial/kế toán, basis, kỳ và nguồn chứng nhận |

Xem thêm [Semantic Layer và APE](../semantic-layer-ape/README.md). Cùng định nghĩa metric dùng lại được qua các dimension customer, agent và product; nếu điều kiện ghi nhận thay đổi bản chất câu hỏi, đặt tên biến thể khác. Không cộng APE theo cả người bán và người phục vụ khi credit bị trùng.

## 7. Data Architecture đề xuất

```mermaid
flowchart TD
  C[Customer 360 / Party Roles]
  A[Agent 360 / Distributor]
  P[Product 360 / Product Version]
  C --> R[Policy Relationship & Effective History]
  A --> R
  P --> R
  R --> F[Policy / Coverage / Payment / Claim / Interaction Facts]
  F --> S[Enterprise Semantic Layer]
  S --> I[Insights / Intelligence / Actions]
  I --> O[Outcome Measurement & Feedback]
```

| Domain / entity | Grain và quan hệ |
| --- | --- |
| Party, CustomerRole | Một cá nhân/tổ chức; một người có thể là policyholder, insured, beneficiary, payer trong nhiều hợp đồng |
| Agent, AgentAssignment | Một tư vấn viên hoặc distributor; assignment theo policy, role, effective-from/to; tách bán và chăm sóc, chia credit có kiểm soát |
| ProductVersion, Coverage | Phiên bản hiệu lực của sản phẩm; hợp đồng có thể có nhiều coverage/rider |
| Policy, PolicyParty, PolicyCoverage | Hợp đồng, quan hệ vai trò và coverage; tránh join many-to-many không kiểm soát |
| Premium, Claim, Interaction, Complaint | Các sự kiện ở grain riêng, thời gian nghiệp vụ và thời gian ghi nhận, nguồn đi kèm |
| Metric / Semantic Model | Metric có owner, công thức, grain, filters, thời điểm chốt, nguồn, version, kiểm thử và reconciliation |

360 là data product/hồ sơ tổng hợp logic, không nhất thiết là một bảng vật lý khổng lồ. Có thể bắt đầu từ conformed entities, relationship bridges và các fact phù hợp; sau đó tạo các view theo use case. Phân quyền, consent/usage purpose, retention policy, masking và audit cần phù hợp quy định và chính sách đã duyệt; không đưa dữ liệu cá nhân hay sức khỏe vào hệ thống chia sẻ ngoài phạm vi.

## 8. Roadmap ứng dụng và cách kiểm chứng

1. **Foundation:** thống nhất Party/Policy/Product/Agent ID, vai trò, product version và lịch sử assignment. Định nghĩa APE, VNB, persistency với Business/Actuarial.
2. **Customer Insight:** Customer 360, portfolio, segmentation, retention signals.
3. **Agent Insight:** hiệu suất và chất lượng, lịch sử chăm sóc, agent lifecycle và coaching; so sánh theo cohort, sản phẩm và kênh.
4. **Product Insight:** product performance, profitability, suitability, protection gap và phản hồi.
5. **Connected Intelligence:** use case persistency hoặc Next Best Action; đo outcome so với baseline/control, có guardrails về suitability, complaints và fairness. Ưu tiên hỗ trợ khách hàng thay vì chỉ upsell.

Checklist: [ ] Đã xác định grain và khóa chống trùng. [ ] Có khả năng phân tích cùng cohort xuyên ba domain. [ ] Có mapping lịch sử và xử lý agent null/direct. [ ] KPI đối soát được và không double count. [ ] Hành động có owner, tín hiệu kết quả và tiêu chí dừng. [ ] Đã kiểm tra privacy, consent và kiểm soát phù hợp sản phẩm.

Nếu nguồn lực hạn chế, có thể triển khai Customer trước, nhưng hợp đồng và khóa liên kết Agent/Product cần được tính tới ngay trong kiến trúc. Channel, Claim, Service và Risk Insight có thể trở thành domain độc lập theo nhu cầu.

## 9. Nguồn công khai — link và đoạn cần đọc

Các nguồn được tra cứu/đối chiếu ngày 31/12/2026. Bên dưới là diễn giải, không phải bản sao các báo cáo.

1. [McKinsey — How personalization at scale can invigorate Asian insurers (02/12/2022)](https://www.mckinsey.com/industries/financial-services/our-insights/how-personalization-at-scale-can-invigorate-asian-insurers): phần mở đầu và personalization maturity journey; so sánh tần suất tiếp xúc và cá nhân hóa.
2. [McKinsey — Elevating customer experience: A win–win for insurers and customers (21/09/2023)](https://www.mckinsey.com/industries/financial-services/our-insights/insurance/elevating-customer-experience-a-win-win-for-insurers-and-customers): About the research, omnichannel journey, human touch, product complexity; số liệu khảo sát Bắc Mỹ.
3. [LIMRA/LOMA — Consumer Expectations of Technology When Shopping for Life Insurance (2024), PDF trang 10](https://www.limra.com/globalassets/limra-loma/events-learning-and-networking/conferences/2024/life-insurance--annuity-conference/presentations/session-2.2-consumer-expectations-of-technology-when-shopping-for-life-insurance.pdf#page=10): phân phối theo tư vấn viên và kết hợp online/offline; slide dẫn LIMRA MarketFacts 2023 và Insurance Barometer Study 2023.
4. [McKinsey — Insurer of the future: Are Asian insurers keeping up with AI advances? (2023)](https://www.mckinsey.com/industries/financial-services/our-insights/insurer-of-the-future-are-asian-insurers-keeping-up-with-ai-advances): mục Digital hybrid agency; tuyển dụng, tăng năng suất, giữ agent và coaching.
5. [McKinsey — How AI will reshape the economics of insurance: A CEO’s guide to strategy (23/07/2026)](https://www.mckinsey.com/industries/financial-services/our-insights/how-ai-will-reshape-the-economics-of-insurance-a-ceos-guide-to-strategy): vai trò trung gian và chi phí phân phối.
6. [EIOPA — Insurance Distribution Directive, Article 25: Product oversight and governance requirements](https://www.eiopa.europa.eu/rulebook/idd-insurance-distribution-directive/article-2643_en): target market, distribution strategy, product review; quy định EU.
7. [SOA & LL Global — Guaranteed Issue and Simplified Issue Life Persistency Study (2013), PDF trang 19](https://www.soa.org/globalassets/assets/Files/Research/Exp-Study/research-2013-gisi-study.pdf#page=19): Figure GI 8, Table GI 9; so sánh lapse theo policy count và face amount. Xem thêm PDF trang 9 về giới hạn mẫu.
8. [SOA & LL Global — 2009–13 Lapse/Surrender and Premium Persistency Experience for Flexible Premium Universal Life Products (2018), PDF trang 39](https://www.soa.org/globalassets/assets/files/resources/research-report/2018/2009-13-universal-life-products.pdf#page=39): Figures 44–45, khác biệt theo product type và distribution channel.
9. [McKinsey — Unlocking the potential of deeper customer-agent-insurer relationships (29/11/2021)](https://www.mckinsey.com/industries/financial-services/our-insights/unlocking-the-potential-of-deeper-customer-agent-insurer-relationships): case cross-selling, Exhibit 2 và phần propensity score; kết nối nhiều nguồn dữ liệu với hoạt động thực tế của đại lý.

**Giới hạn:** Các case tư vấn, khảo sát quốc tế, nghiên cứu actuarial lịch sử và quy định EU hỗ trợ luận điểm nhưng không xác nhận tỷ lệ hoặc mô hình nhân quả riêng cho Việt Nam. Bảng dữ liệu, roadmap, sơ đồ, KPI và ví dụ là thiết kế tổng hợp đề xuất; cần xác thực trong bối cảnh triển khai, không chứa dữ liệu doanh nghiệp hay khách hàng thật.

**Thông điệp cho Business:** Customer Insight giúp hiểu ai cần được phục vụ. Agent Insight giúp hiểu chất lượng và cách phục vụ. Product Insight giúp hiểu giải pháp và giá trị được cung cấp. Kết nối các domain giúp biến insight thành quyết định có trách nhiệm.

[← Knowledge Library](../../knowledge.html)
