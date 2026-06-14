import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/home_page.dart', 'r') as f:
    content = f.read()

target = '''                // Son Analizler
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Son Analizler',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white.withOpacity(0.92) : Colors.grey.shade800,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _onTabChanged(2),
                      child: Text(
                        'Tümünü Gör',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                if (_isLoadingHistory)
                  const Center(child: CircularProgressIndicator())
                else if (_history.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.cardDark : Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.history, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Henüz analiz yapmadınız',
                          style: GoogleFonts.poppins(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                else
                  ..._history.take(3).map((record) => _buildHomeHistoryCard(record)),'''

replacement = '''                // Son Analizler (Expandable Card)
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.withOpacity(0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      collapsedIconColor: isDark ? Colors.white : Colors.black87,
                      iconColor: AppTheme.primaryGreen,
                      tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      title: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.history, color: Colors.blue, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            'Son Analizler',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                          child: Column(
                            children: [
                              if (_isLoadingHistory)
                                const Center(child: CircularProgressIndicator())
                              else if (_history.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Henüz analiz yapmadınız',
                                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                                  ),
                                )
                              else
                                ..._history.take(3).map((record) => _buildHomeHistoryCard(record)),
                              
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () => _onTabChanged(2),
                                  style: TextButton.styleFrom(
                                    backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text(
                                    'Tümünü Gör',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),'''

if target in content:
    content = content.replace(target, replacement)
else:
    print("TARGET NOT FOUND!")

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/home_page.dart', 'w') as f:
    f.write(content)

