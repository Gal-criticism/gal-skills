# Working ER diagram

The diagram below covers the relationships used most often in collection and analysis tasks. It is a simplified working view. The official one-page ER diagram is available at `https://erogamescape.org/~ap2/ero/toukei_kaiseki/sql_doc/A5_ER.pdf`.

```mermaid
erDiagram
    brandlist ||--o{ gamelist : brands
    gamelist ||--o{ shokushu : has
    createrlist ||--o{ shokushu : works_on
    gamelist ||--o{ userreview : receives
    myuser ||--o{ userreview : writes
    gamelist ||--o{ reviewpagelist : reviewed_by
    homepagelist ||--o{ reviewpagelist : hosts
    gamelist ||--o{ povgroups : tagged_with_pov
    povlist ||--o{ povgroups : defines
    myuser ||--o{ povgroups : assigns
    gamelist ||--o{ userreview_with_tag : tagged
    taglist ||--o{ userreview_with_tag : names
    myuser ||--o{ userreview_with_tag : assigns
    gamelist ||--o{ attributegroupsboolean : has_attribute
    attributelist ||--o{ attributegroupsboolean : defines
    gamelist ||--o{ support_platform : tested_on
    platformlist ||--o{ support_platform : names
    gamelist ||--o{ belong_to_gamegroup_list : belongs_to
    gamegrouplist ||--o{ belong_to_gamegroup_list : contains
    gamelist ||--o{ connection_between_lists_of_games : subject
    gamelist ||--o{ connection_between_lists_of_games : related

    brandlist {
        integer id PK
        text brandname
        text kind
        text url
    }
    gamelist {
        integer id PK
        text gamename
        date sellday
        integer brandname FK
        boolean erogame
        boolean okazu
        integer count2
        text model
        text shoukai
    }
    createrlist {
        integer id PK
        text name
    }
    shokushu {
        integer id PK
        integer game FK
        integer creater FK
        integer shubetu
        text shubetu_detail_name
    }
    userreview {
        integer game FK
        text uid FK
        integer tokuten
        boolean play
        boolean giveup
        integer okazu_tokuten
    }
```

`myuser` is shown as a relationship anchor because review and POV records refer to it. User identity fields are not needed for ordinary release collection and should not be selected unless the request requires them.
