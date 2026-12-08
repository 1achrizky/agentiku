saya ingin buat beberapa agent di hermes. 
1. Ticketing : menerima issue. kategori berupa New Project, Improvement(new feature), bug fixing. Lanjutkan delegasi ke agent Project-docs.
2. Project-docs : dari hasil ticket, jadikan overview/PRD menghasilkan README.md. Buat sprint baru bila new project/new feature. Perbaiki/update sprint bila itu Bug Fixing.
Lanjutkan delegasi ke agent Tech-docs
3. Tech-docs:  buat dir Technical. isinya:
- UI_Flow.md
- Data_Model.md
- API_Contract.md
4. WI-builder: buat dir Work_Items, isinya:
~ Backend
~ Frontend_Web
~ Frontend_Mobile




<Project-name>: root/main
README.md : project overview/PRD.
<MN1-Aaaa-aaa> : dir menu 1
README.md : overview menu
<Sprints> : dir didalam menu. ada beberapa dir Sprint
<Sprint_1> : ada 2 element(README dan dir Technical)
 README.md : overview sprint
 <Technical> :
  - UI_Flow,md
  - Data_model.md
  - API_Contract.md 
  - <Work_Items>
    - Backend.md 
    - Frontend_Web.md
    - Frontend_Mobile.md


Template Technical =======
API_Contract.md
1. Endpoind Overview. Tabel column: #, Method(POST,GET,PUT,PATCH,etc), Endpoint, Status (CREATE|CHANGE), Roles (Admin Sekolah, Teacher, etc)

2. Detail tiap endpoint. eg: PUT /<aaa>/<bbb>
   - Notes: 
   - Authorizaton: SSO/etc
   - Headers: 
   - Field Rules: table: Field, Required, Type, Notes
   - Request Body (json {....})
   - Response - 200 OK, 201 Created, 400 Bad Request, etc. - (json {....})
  


Template WI_Builder (Work Items)=======
Backend.md/Frontend_Web.md/Frontend_Mobile.md
1. Summary: table column: ID, Title, Related API, Status
2, Detail
  - WI-BE-1(backend), WI-FEW-1(Frontend Web),WI-FEM-1(Frontend Mobile) : Aaaa Aaaa Aaa
    - Status : TODO|PROGRESS|REVIEW|DONE
    - Related API: 
    - Description:
    - Acceptance Criteria
  - 
