package com.anonym.backend.administration;

import lombok.Getter;
import lombok.Setter;

/**
 * Global administration statistics for the ANONYM backend.
 */
@Getter
@Setter
public class AdminStats {

    private long totalUsers;
    private long totalMessages;
    private long totalReports;
    private long activeLinks;
}
